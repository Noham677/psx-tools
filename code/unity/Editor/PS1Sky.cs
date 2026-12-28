// Assets/Editor/PS1Sky.cs
// Select the 6 images of a unity_6_sided folder, then use Assets > Create > PS1 Skybox.
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEngine;

public static class PS1Sky
{
    [MenuItem("Assets/Create/PS1 Skybox")]
    static void Create()
    {
        var paths = Selection.objects.OfType<Texture2D>().Select(AssetDatabase.GetAssetPath).ToArray();
        var material = Build(paths);
        if (material != null) RenderSettings.skybox = material;
    }

    public static Material Build(string[] paths)
    {
        var material = new Material(Shader.Find("Skybox/6 Sided"));
        foreach (var slot in new[] { "Front", "Back", "Left", "Right", "Up", "Down" })
        {
            var path = paths.FirstOrDefault(p => Path.GetFileNameWithoutExtension(p).EndsWith("_" + slot));
            if (path == null) { Debug.LogError("Select the 6 images. Missing: " + slot); return null; }
            var importer = (TextureImporter)AssetImporter.GetAtPath(path);
            importer.filterMode = FilterMode.Point;                                // hard pixels
            importer.wrapMode = TextureWrapMode.Clamp;                             // no line between the faces
            importer.mipmapEnabled = false;
            importer.npotScale = TextureImporterNPOTScale.None;
            importer.textureCompression = TextureImporterCompression.Uncompressed; // keeps the dither
            importer.SaveAndReimport();
            material.SetTexture("_" + slot + "Tex", AssetDatabase.LoadAssetAtPath<Texture2D>(path));
        }
        AssetDatabase.CreateAsset(material, Path.GetDirectoryName(paths[0]) + "/PS1 Skybox.mat");
        return material;
    }
}
