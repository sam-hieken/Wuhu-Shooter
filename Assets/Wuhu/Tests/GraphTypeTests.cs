using NUnit.Framework;
using Unity.VisualScripting;

namespace Wuhu.Tests
{
    // Graphs store these types by name, without an assembly, so moving or renaming one breaks them silently.
    public class GraphTypeTests
    {
        [TestCase("FollowPath")]
        [TestCase("RegisterMouse")]
        [TestCase("ThirdPersonZoomCM")]
        [TestCase("ScaleLensFlare")]
        public void ResolvesTypeUsedByGraphs(string typeName)
        {
            Assert.That(RuntimeCodebase.TryDeserializeType(typeName, out _), Is.True);
        }
    }
}
