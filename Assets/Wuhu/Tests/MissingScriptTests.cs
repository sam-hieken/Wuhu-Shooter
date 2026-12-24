using System.Linq;
using NUnit.Framework;
using UnityEditor;
using UnityEngine;

namespace Wuhu.Tests
{
    public class MissingScriptTests
    {
        // A deleted or moved script leaves a component behind that only warns at run time.
        [Test]
        public void NoPrefabOrSceneRefersToAMissingScript()
        {
            var files = AssetDatabase.FindAssets("t:Prefab t:Scene", new[] { "Assets" }).Select(AssetDatabase.GUIDToAssetPath);
            var broken = files.SelectMany(path => System.IO.File.ReadLines(path)
                    .Where(line => line.Contains("m_Script: {fileID: 11500000, guid: "))
                    .Select(line => line.Split(new[] { "guid: " }, System.StringSplitOptions.None)[1].Split(',')[0])
                    .Distinct()
                    .Where(guid => string.IsNullOrEmpty(AssetDatabase.GUIDToAssetPath(guid))
                        || !System.IO.File.Exists(System.IO.Path.GetFullPath(AssetDatabase.GUIDToAssetPath(guid))))
                    .Select(guid => path + " " + guid))
                .ToArray();

            Assert.That(broken, Is.Empty);
        }
    }
}
