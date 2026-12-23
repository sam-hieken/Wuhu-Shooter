using System;
using System.Linq;
using System.Reflection;
using System.Runtime.CompilerServices;
using NUnit.Framework;
using UnityEngine.Assemblies;

namespace Wuhu.Tests
{
    // Static state leaks between tests and can't be swapped for a fake. Static methods and constants are fine.
    public class StaticStateTests
    {
        [Test]
        public void NoMutableStaticState()
        {
            const BindingFlags flags = BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

            var found = CurrentAssemblies.GetLoadedAssemblies()
                .Where(a => IsOurs(a.GetName().Name))
                .SelectMany(a => a.GetTypes())
                .Where(t => !t.IsDefined(typeof(CompilerGeneratedAttribute), false))
                .SelectMany(t => t.GetFields(flags))
                .Where(IsMutable)
                .Select(f => $"{f.DeclaringType.FullName}.{f.Name}");

            Assert.That(found, Is.Empty, "Mutable static state found. Use an instance owned by the scene instead.");
        }

        static bool IsOurs(string name) =>
            name == "Assembly-CSharp" || (name.StartsWith("Wuhu.") && !name.EndsWith(".Tests"));

        static bool IsMutable(FieldInfo field) =>
            !field.IsLiteral && !(field.IsInitOnly && IsReadOnly(field.FieldType));

        // A readonly List or array can still have its contents changed. Use IReadOnlyList for constant tables.
        static bool IsReadOnly(Type type) =>
            type.IsValueType || type == typeof(string) || (type.IsInterface && type.Name.StartsWith("IReadOnly"));
    }
}
