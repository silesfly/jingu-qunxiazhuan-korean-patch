using System;
using System.Collections.Generic;
using System.Reflection;
using HarmonyLib;
using JinGuKoreanPatch;

namespace JinGuKoreanPatch.Tests
{
    // Hook class whose target type no longer exists in the game build under test.
    // Declared before Patch_Live so the legacy (v1.0.2) loop hits it first.
    [HarmonyPatch(typeof(StubTargets.Victim), "Echo")]
    internal static class Patch_TargetTypeGone
    {
        private static bool Prefix(string value, ref string __result)
        {
            __result = "korean";
            return false;
        }
    }

    // Hook class whose target type still exists: it must be registered even though the class above fails.
    [HarmonyPatch(typeof(StubTargets.Stable), "Value")]
    internal static class Patch_Live
    {
        private static bool Prefix(ref string __result)
        {
            __result = "korean";
            return false;
        }
    }

    internal static class Program
    {
        private static int _failed;

        private static void Check(string name, bool ok, string detail = null)
        {
            Console.WriteLine((ok ? "[PASS] " : "[FAIL] ") + name + (detail == null ? "" : " (" + detail + ")"));
            Console.Out.Flush();
            if (!ok) _failed++;
        }

        // Verbatim replay of the v1.0.2 registration loop: the HarmonyPatch attribute lookup is
        // outside the try, so a single class pointing at a removed type aborts the whole loop.
        private static void LegacyReplay(Harmony harmony, Type[] types)
        {
            foreach (var type in types)
            {
                if (type.GetCustomAttribute<HarmonyPatch>() == null)
                    continue;
                try
                {
                    harmony.CreateClassProcessor(type).Patch();
                }
                catch (Exception ex)
                {
                    Console.WriteLine("  (legacy loop caught) " + type.Name + ": " + ex.Message);
                }
            }
        }

        private static int Main()
        {
            try { return Run(); }
            catch (Exception ex)
            {
                Console.WriteLine("CRASH " + ex.GetType().FullName + ": " + ex.Message);
                for (var inner = ex.InnerException; inner != null; inner = inner.InnerException)
                    Console.WriteLine("INNER " + inner.GetType().FullName + ": " + inner.Message);
                return 3;
            }
        }

        private static int Run()
        {
            var warnings = new List<string>();

            Console.WriteLine("=== T3: missing target type must skip only that hook");
            var harmony = new Harmony("jingu.t3.fixed");
            int skipped = HarmonyBootstrap.Register(harmony, typeof(Program).Assembly, warnings.Add);
            Check("live hook registered", StubTargets.Stable.Value() == "korean", StubTargets.Stable.Value());
            Check("exactly one class skipped", skipped == 1, "skipped=" + skipped);
            Check("warning names the skipped class",
                warnings.Count == 1 && warnings[0].Contains("Patch_TargetTypeGone"),
                warnings.Count == 0 ? "no warning" : warnings[0]);
            harmony.UnpatchSelf();
            Check("unpatch restored original", StubTargets.Stable.Value() == "orig", StubTargets.Stable.Value());

            Console.WriteLine("=== T3: legacy loop (v1.0.2) loses every hook in the same situation");
            var legacy = new Harmony("jingu.t3.legacy");
            bool threw = false;
            try
            {
                LegacyReplay(legacy, new[] { typeof(Patch_TargetTypeGone), typeof(Patch_Live) });
            }
            catch (Exception ex)
            {
                threw = true;
                Console.WriteLine("  legacy loop aborted: " + ex.GetType().Name + ": " + ex.Message);
            }
            Check("legacy loop aborts", threw);
            Check("legacy loop registered nothing", StubTargets.Stable.Value() == "orig", StubTargets.Stable.Value());

            Console.WriteLine(_failed == 0 ? "T3 RESULT: PASS" : "T3 RESULT: FAIL (" + _failed + ")");
            return _failed == 0 ? 0 : 1;
        }
    }
}
