using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Reflection;
using System.Runtime.Serialization;
using System.Text;
using BepInEx;
using BepInEx.Logging;
using HarmonyLib;
using TMPro;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace JinGuKoreanPatch
{
    [BepInPlugin("com.hyupwiki.jingu.koreanpatch", "JinGu Korean Patch (금고군협전 한국어 패치)", "1.0.3")]
    public sealed class JinGuKoreanPatchPlugin : BaseUnityPlugin
    {
        internal static ManualLogSource Log;
        internal static string PluginDir;

        internal static readonly Dictionary<int, string> IdMap = new Dictionary<int, string>(32768);
        internal static readonly Dictionary<string, string> ExactMap = new Dictionary<string, string>(StringComparer.Ordinal);

        internal static Font KoreanSansFont;
        internal static Font KoreanSerifFont;
        internal static TMP_FontAsset KoreanSansTmp;
        internal static TMP_FontAsset KoreanSerifTmp;

        private static bool _fontsInitialized;
        private static readonly HashSet<int> OrigFontHasHangul = new HashSet<int>();
        private static readonly HashSet<int> OrigFontNoHangul = new HashSet<int>();

        [ThreadStatic]
        internal static bool InTextHook;

        private Harmony _harmony;

        private void Awake()
        {
            Log = Logger;
            PluginDir = Path.GetDirectoryName(Info.Location) ?? AppDomain.CurrentDomain.BaseDirectory;

            LoadTsvIdMap(Path.Combine(PluginDir, "data", "translations_by_id.tsv"));
            LoadTsvExactMap(Path.Combine(PluginDir, "data", "translations_exact.tsv"));
            TryInitFonts();

            SceneManager.sceneLoaded += OnSceneLoaded;

            _harmony = new Harmony("com.hyupwiki.jingu.koreanpatch");
            int skipped = HarmonyBootstrap.Register(_harmony, Assembly.GetExecutingAssembly(),
                message => Log.LogWarning(message));
            if (skipped > 0)
                Log.LogWarning($"{skipped} Harmony patch class(es) skipped; the rest are registered.");

            StartCoroutine(DelayedInitialSweep());
            Log.LogInfo(
                $"JinGu Korean Patch v1.0.3 ready | IdMap={IdMap.Count}, ExactMap={ExactMap.Count}, " +
                $"SansFont={(KoreanSansFont != null ? "OK" : "NULL")}, SerifFont={(KoreanSerifFont != null ? "OK" : "NULL")}, " +
                $"TmpFont={(KoreanSansTmp != null ? "OK" : "NULL")}");
        }

        private IEnumerator DelayedInitialSweep()
        {
            yield return null;
            TryInitFonts();
            SweepLoadedUi();
            yield return new WaitForSeconds(0.5f);
            SweepLoadedUi();
        }

        private void OnSceneLoaded(Scene scene, LoadSceneMode mode)
        {
            TryInitFonts();
            SweepLoadedUi();
        }

        private static string UnescapeTsv(string s)
        {
            if (string.IsNullOrEmpty(s) || s.IndexOf('\\') < 0)
                return s;
            var sb = new StringBuilder(s.Length);
            for (int i = 0; i < s.Length; i++)
            {
                if (s[i] == '\\' && i + 1 < s.Length)
                {
                    char c = s[i + 1];
                    if (c == 'n') { sb.Append('\n'); i++; continue; }
                    if (c == 'r') { sb.Append('\r'); i++; continue; }
                    if (c == 't') { sb.Append('\t'); i++; continue; }
                    if (c == '\\') { sb.Append('\\'); i++; continue; }
                }
                sb.Append(s[i]);
            }
            return sb.ToString();
        }

        private static void LoadTsvIdMap(string path)
        {
            if (!File.Exists(path))
            {
                Log.LogWarning($"Missing translation table: {path}");
                return;
            }
            foreach (var line in File.ReadLines(path, Encoding.UTF8))
            {
                if (string.IsNullOrEmpty(line)) continue;
                int tab = line.IndexOf('\t');
                if (tab <= 0) continue;
                if (int.TryParse(line.Substring(0, tab), out int id))
                {
                    IdMap[id] = UnescapeTsv(line.Substring(tab + 1));
                }
            }
        }

        private static void LoadTsvExactMap(string path)
        {
            if (!File.Exists(path))
                return;
            foreach (var line in File.ReadLines(path, Encoding.UTF8))
            {
                if (string.IsNullOrEmpty(line)) continue;
                int tab = line.IndexOf('\t');
                if (tab <= 0) continue;
                string key = UnescapeTsv(line.Substring(0, tab));
                string val = UnescapeTsv(line.Substring(tab + 1));
                if (!string.IsNullOrEmpty(key) && !string.IsNullOrEmpty(val))
                {
                    ExactMap[key] = val;
                }
            }
        }

        private static Font CreateFontFromTtf(string ttfPath)
        {
            if (!File.Exists(ttfPath))
                return null;
            try
            {
                var m = typeof(Font).GetMethod(
                    "Internal_CreateFontFromPath",
                    BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static);
                if (m == null)
                    return null;
                var font = (Font)FormatterServices.GetUninitializedObject(typeof(Font));
                m.Invoke(null, new object[] { font, ttfPath });
                if (font != null)
                {
                    font.name = "JinGuKo_" + Path.GetFileNameWithoutExtension(ttfPath);
                    font.hideFlags = HideFlags.HideAndDontSave;
                }
                return font;
            }
            catch (Exception ex)
            {
                Log.LogWarning($"CreateFontFromTtf({ttfPath}) failed: {ex.Message}");
                return null;
            }
        }

        private static Font CreateDynamicOsFont(string[] names, int size)
        {
            try
            {
                var m = typeof(Font).GetMethod(
                    "Internal_CreateDynamicFont",
                    BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static);
                if (m == null)
                    return null;
                var font = (Font)FormatterServices.GetUninitializedObject(typeof(Font));
                m.Invoke(null, new object[] { font, names, size });
                if (font != null)
                {
                    font.name = "JinGuKo_OSFallback";
                    font.hideFlags = HideFlags.HideAndDontSave;
                }
                return font;
            }
            catch (Exception ex)
            {
                Log.LogWarning($"CreateDynamicOsFont failed: {ex.Message}");
                return null;
            }
        }

        internal static void TryInitFonts()
        {
            if (_fontsInitialized)
                return;
            try
            {
                string fontsDir = Path.Combine(PluginDir, "fonts");
                string sansPath = Path.Combine(fontsDir, "NotoSansKR-Medium.ttf");
                string serifPath = Path.Combine(fontsDir, "SongMyung-Regular.ttf");

                if (KoreanSansFont == null)
                    KoreanSansFont = CreateFontFromTtf(sansPath);
                if (KoreanSerifFont == null)
                    KoreanSerifFont = CreateFontFromTtf(serifPath);

                if (KoreanSansFont == null)
                    KoreanSansFont = CreateDynamicOsFont(new[] { "Malgun Gothic", "맑은 고딕", "NanumGothic", "Gulim" }, 24);
                if (KoreanSerifFont == null)
                    KoreanSerifFont = KoreanSansFont;

                if (KoreanSansFont != null && KoreanSansTmp == null)
                {
                    try
                    {
                        KoreanSansTmp = TMP_FontAsset.CreateFontAsset(
                            KoreanSansFont, 90, 9,
                            UnityEngine.TextCore.LowLevel.GlyphRenderMode.SDFAA,
                            2048, 2048, AtlasPopulationMode.Dynamic, true);
                        if (KoreanSansTmp != null)
                        {
                            KoreanSansTmp.name = "JinGuKo_NotoSansKR_SDF";
                            KoreanSansTmp.hideFlags = HideFlags.HideAndDontSave;
                            if (KoreanSansTmp.material != null)
                                KoreanSansTmp.material.hideFlags = HideFlags.HideAndDontSave;
                        }
                    }
                    catch (Exception ex)
                    {
                        Log.LogWarning($"TMP_FontAsset sans init warning: {ex.Message}");
                    }
                }

                if (KoreanSerifFont != null && KoreanSerifFont != KoreanSansFont && KoreanSerifTmp == null)
                {
                    try
                    {
                        KoreanSerifTmp = TMP_FontAsset.CreateFontAsset(
                            KoreanSerifFont, 90, 9,
                            UnityEngine.TextCore.LowLevel.GlyphRenderMode.SDFAA,
                            2048, 2048, AtlasPopulationMode.Dynamic, true);
                        if (KoreanSerifTmp != null)
                        {
                            KoreanSerifTmp.name = "JinGuKo_SongMyung_SDF";
                            KoreanSerifTmp.hideFlags = HideFlags.HideAndDontSave;
                            if (KoreanSerifTmp.material != null)
                                KoreanSerifTmp.material.hideFlags = HideFlags.HideAndDontSave;
                        }
                    }
                    catch { }
                }

                if (KoreanSansFont != null)
                {
                    _fontsInitialized = true;
                    InjectIntoAllLoadedTmpFonts();
                }
            }
            catch (Exception ex)
            {
                Log.LogWarning($"TryInitFonts exception: {ex.Message}");
            }
        }

        internal static bool HasCjk(string s)
        {
            if (string.IsNullOrEmpty(s)) return false;
            for (int i = 0; i < s.Length; i++)
            {
                char c = s[i];
                if (c >= '\u4e00' && c <= '\u9fff')
                    return true;
            }
            return false;
        }

        internal static bool HasHangul(string s)
        {
            if (string.IsNullOrEmpty(s)) return false;
            for (int i = 0; i < s.Length; i++)
            {
                char c = s[i];
                if ((c >= '\uac00' && c <= '\ud7a3') || (c >= '\u3130' && c <= '\u318f'))
                    return true;
            }
            return false;
        }

        internal static bool TryTranslate(string src, out string translated)
        {
            translated = null;
            if (string.IsNullOrEmpty(src))
                return false;
            if (ExactMap.TryGetValue(src, out translated))
                return true;
            if (IdMap.TryGetValue(src.GetHashCode(), out translated))
                return true;
            return false;
        }

        private static bool IsCalligraphyFontName(string name)
        {
            if (string.IsNullOrEmpty(name)) return false;
            return name.IndexOf("楷", StringComparison.Ordinal) >= 0
                || name.IndexOf("书", StringComparison.Ordinal) >= 0
                || name.IndexOf("書", StringComparison.Ordinal) >= 0
                || name.IndexOf("毛笔", StringComparison.Ordinal) >= 0
                || name.IndexOf("标题", StringComparison.Ordinal) >= 0
                || name.IndexOf("Title", StringComparison.OrdinalIgnoreCase) >= 0
                || name.IndexOf("Brush", StringComparison.OrdinalIgnoreCase) >= 0
                || name.IndexOf("Song", StringComparison.OrdinalIgnoreCase) >= 0;
        }

        internal static void EnsureUiFont(Text uiText)
        {
            if (uiText == null) return;
            if (!_fontsInitialized) TryInitFonts();
            if (KoreanSansFont == null) return;

            var cur = uiText.font;
            if (cur == KoreanSansFont || cur == KoreanSerifFont)
                return;

            if (cur != null)
            {
                int fid = cur.GetInstanceID();
                if (OrigFontHasHangul.Contains(fid))
                    return;
                if (!OrigFontNoHangul.Contains(fid))
                {
                    // Test representative Hangul syllables ('가', '한', '협')
                    bool supports = cur.HasCharacter('가') && cur.HasCharacter('한') && cur.HasCharacter('협');
                    if (supports)
                    {
                        OrigFontHasHangul.Add(fid);
                        return;
                    }
                    OrigFontNoHangul.Add(fid);
                }
            }

            string origName = cur != null ? cur.name : string.Empty;
            uiText.font = (KoreanSerifFont != null && IsCalligraphyFontName(origName))
                ? KoreanSerifFont
                : KoreanSansFont;
        }

        internal static void EnsureTmpFallback(TMP_FontAsset fontAsset)
        {
            if (fontAsset == null) return;
            if (!_fontsInitialized) TryInitFonts();
            if (KoreanSansTmp == null || fontAsset == KoreanSansTmp || fontAsset == KoreanSerifTmp)
                return;

            var preferred = (KoreanSerifTmp != null && IsCalligraphyFontName(fontAsset.name))
                ? KoreanSerifTmp
                : KoreanSansTmp;

            if (fontAsset.fallbackFontAssetTable == null)
                fontAsset.fallbackFontAssetTable = new List<TMP_FontAsset>();
            if (!fontAsset.fallbackFontAssetTable.Contains(preferred))
                fontAsset.fallbackFontAssetTable.Insert(0, preferred);
            if (preferred != KoreanSansTmp && !fontAsset.fallbackFontAssetTable.Contains(KoreanSansTmp))
                fontAsset.fallbackFontAssetTable.Add(KoreanSansTmp);
        }

        internal static void InjectIntoAllLoadedTmpFonts()
        {
            if (KoreanSansTmp == null) return;
            try
            {
                var globals = TMP_Settings.fallbackFontAssets;
                if (globals != null)
                {
                    if (!globals.Contains(KoreanSansTmp))
                        globals.Add(KoreanSansTmp);
                    if (KoreanSerifTmp != null && !globals.Contains(KoreanSerifTmp))
                        globals.Add(KoreanSerifTmp);
                }
            }
            catch { }

            foreach (var fa in Resources.FindObjectsOfTypeAll<TMP_FontAsset>())
            {
                EnsureTmpFallback(fa);
            }
        }

        internal static void SweepLoadedUi()
        {
            InjectIntoAllLoadedTmpFonts();
            foreach (var uiText in Resources.FindObjectsOfTypeAll<Text>())
            {
                if (uiText == null) continue;
                EnsureUiFont(uiText);
                string cur = uiText.text;
                if (!string.IsNullOrEmpty(cur) && HasCjk(cur) && TryTranslate(cur, out string ko))
                {
                    InTextHook = true;
                    try { uiText.text = ko; }
                    finally { InTextHook = false; }
                }
            }
            foreach (var tmp in Resources.FindObjectsOfTypeAll<TMP_Text>())
            {
                if (tmp == null) continue;
                if (tmp.font != null) EnsureTmpFallback(tmp.font);
                string cur = tmp.text;
                if (!string.IsNullOrEmpty(cur) && HasCjk(cur) && TryTranslate(cur, out string ko))
                {
                    InTextHook = true;
                    try { tmp.text = ko; }
                    finally { InTextHook = false; }
                }
            }
        }
    }

    [HarmonyPatch(typeof(LanguageUtils), nameof(LanguageUtils.GetStr), new[] { typeof(string) })]
    internal static class Patch_LanguageUtils_GetStr_String
    {
        private static bool Prefix(string pre, ref string __result)
        {
            if (string.IsNullOrEmpty(pre))
                return true;
            if (JinGuKoreanPatchPlugin.TryTranslate(pre, out string ko))
            {
                __result = ko;
                return false;
            }
            return true;
        }
    }

    [HarmonyPatch(typeof(LanguageUtils), nameof(LanguageUtils.GetStr), new[] { typeof(int), typeof(string) })]
    internal static class Patch_LanguageUtils_GetStr_IntString
    {
        private static bool Prefix(int id, string pre, ref string __result)
        {
            if (JinGuKoreanPatchPlugin.IdMap.TryGetValue(id, out string ko))
            {
                __result = ko;
                return false;
            }
            if (!string.IsNullOrEmpty(pre) && JinGuKoreanPatchPlugin.ExactMap.TryGetValue(pre, out ko))
            {
                __result = ko;
                return false;
            }
            return true;
        }
    }

    [HarmonyPatch(typeof(LanguageUtils), nameof(LanguageUtils.GetLanguage), MethodType.Getter)]
    internal static class Patch_LanguageUtils_GetLanguage
    {
        private static bool Prefix(ref string __result)
        {
            __result = "한국어";
            return false;
        }
    }

    [HarmonyPatch(typeof(Text), "OnEnable")]
    internal static class Patch_UiText_OnEnable
    {
        private static void Postfix(Text __instance)
        {
            if (__instance == null) return;
            JinGuKoreanPatchPlugin.EnsureUiFont(__instance);
            if (JinGuKoreanPatchPlugin.InTextHook) return;
            string cur = __instance.text;
            if (!string.IsNullOrEmpty(cur) && JinGuKoreanPatchPlugin.HasCjk(cur)
                && JinGuKoreanPatchPlugin.TryTranslate(cur, out string ko))
            {
                JinGuKoreanPatchPlugin.InTextHook = true;
                try { __instance.text = ko; }
                finally { JinGuKoreanPatchPlugin.InTextHook = false; }
            }
        }
    }

    [HarmonyPatch(typeof(Text), nameof(Text.text), MethodType.Setter)]
    internal static class Patch_UiText_SetText
    {
        private static void Prefix(Text __instance, ref string value)
        {
            if (__instance == null) return;
            JinGuKoreanPatchPlugin.EnsureUiFont(__instance);
            if (JinGuKoreanPatchPlugin.InTextHook || string.IsNullOrEmpty(value)) return;
            if (JinGuKoreanPatchPlugin.HasCjk(value) && JinGuKoreanPatchPlugin.TryTranslate(value, out string ko))
            {
                value = ko;
            }
        }
    }

    [HarmonyPatch(typeof(TMP_Text), nameof(TMP_Text.text), MethodType.Setter)]
    internal static class Patch_TmpText_SetText
    {
        private static void Prefix(TMP_Text __instance, ref string value)
        {
            if (__instance == null) return;
            if (__instance.font != null)
                JinGuKoreanPatchPlugin.EnsureTmpFallback(__instance.font);
            if (JinGuKoreanPatchPlugin.InTextHook || string.IsNullOrEmpty(value)) return;
            if (JinGuKoreanPatchPlugin.HasCjk(value) && JinGuKoreanPatchPlugin.TryTranslate(value, out string ko))
            {
                value = ko;
            }
        }
    }

    // Registers every [HarmonyPatch] class of the given assembly.
    // The Harmony attribute lookup must stay inside the per-class try: when the game no longer has
    // the type that a patch class points at, resolving that attribute throws for that one class
    // instead of aborting the whole registration loop (which would drop every hook).
    internal static class HarmonyBootstrap
    {
        internal static int Register(Harmony harmony, Assembly patchAssembly, Action<string> warn)
        {
            int skipped = 0;
            foreach (var type in patchAssembly.GetTypes())
            {
                try
                {
                    if (type.GetCustomAttribute<HarmonyPatch>() == null)
                        continue;
                    harmony.CreateClassProcessor(type).Patch();
                }
                catch (Exception ex)
                {
                    skipped++;
                    warn?.Invoke($"Harmony patch skipped for {type.Name}: {ex.GetType().Name}: {ex.Message}");
                }
            }
            return skipped;
        }
    }
}
