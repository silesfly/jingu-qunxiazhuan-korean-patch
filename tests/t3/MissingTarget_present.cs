// Compile-time stub: the type the test hook class points at exists here.
// The run-time assembly is MissingTarget_absent.cs (same assembly name, no Victim type),
// which models a game update where the patched type disappeared.
namespace StubTargets
{
    public static class Victim
    {
        public static string Echo(string value)
        {
            return "orig:" + value;
        }
    }
}
