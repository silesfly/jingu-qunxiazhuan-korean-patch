using System.Collections.Generic;
using System.Linq;
using Mono.Cecil;

namespace JinGuFontUnstripper
{
    /// <summary>
    /// BepInEx 5 preloader patcher that restores stripped UnityEngine.Font
    /// native internal calls in memory (no original game files modified on disk).
    /// </summary>
    public static class FontUnstripper
    {
        public static IEnumerable<string> TargetDLLs { get; } = new[]
        {
            "UnityEngine.TextRenderingModule.dll"
        };

        public static void Patch(AssemblyDefinition assembly)
        {
            var module = assembly.MainModule;
            var fontType = module.Types.FirstOrDefault(t => t.FullName == "UnityEngine.Font");
            if (fontType == null)
                return;

            var voidRef = module.TypeSystem.Void;
            var stringRef = module.TypeSystem.String;
            var int32Ref = module.TypeSystem.Int32;
            var stringArrayRef = new ArrayType(stringRef);

            const MethodAttributes icallAttrs =
                MethodAttributes.Public | MethodAttributes.Static | MethodAttributes.HideBySig;

            // public static extern void Internal_CreateFontFromPath(Font self, string fontPath);
            if (!fontType.Methods.Any(m => m.Name == "Internal_CreateFontFromPath"))
            {
                var m = new MethodDefinition("Internal_CreateFontFromPath", icallAttrs, voidRef)
                {
                    ImplAttributes = MethodImplAttributes.InternalCall | MethodImplAttributes.Runtime
                };
                m.Parameters.Add(new ParameterDefinition("self", ParameterAttributes.None, fontType));
                m.Parameters.Add(new ParameterDefinition("fontPath", ParameterAttributes.None, stringRef));
                fontType.Methods.Add(m);
            }

            // public static extern void Internal_CreateDynamicFont(Font self, string[] _names, int size);
            if (!fontType.Methods.Any(m => m.Name == "Internal_CreateDynamicFont"))
            {
                var m = new MethodDefinition("Internal_CreateDynamicFont", icallAttrs, voidRef)
                {
                    ImplAttributes = MethodImplAttributes.InternalCall | MethodImplAttributes.Runtime
                };
                m.Parameters.Add(new ParameterDefinition("self", ParameterAttributes.None, fontType));
                m.Parameters.Add(new ParameterDefinition("_names", ParameterAttributes.None, stringArrayRef));
                m.Parameters.Add(new ParameterDefinition("size", ParameterAttributes.None, int32Ref));
                fontType.Methods.Add(m);
            }
        }
    }
}
