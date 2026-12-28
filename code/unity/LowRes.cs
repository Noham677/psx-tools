// LowRes.cs: put it on the camera (Built-in render pipeline).
using UnityEngine;

[ExecuteInEditMode, RequireComponent(typeof(Camera))]
public class LowRes : MonoBehaviour
{
    public int lines = 240;

    void OnRenderImage(RenderTexture source, RenderTexture target)
    {
        int width = Mathf.RoundToInt(lines * (float)source.width / source.height);
        var small = RenderTexture.GetTemporary(width, lines);
        source.filterMode = small.filterMode = FilterMode.Point;
        Graphics.Blit(source, small);
        Graphics.Blit(small, target);
        RenderTexture.ReleaseTemporary(small);
    }
}
