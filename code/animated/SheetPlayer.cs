// SheetPlayer.cs: put it on a mesh whose material uses the sheet, then press Play.
// Works with the lit shaders of Built-in, URP and HDRP.
using UnityEngine;

[RequireComponent(typeof(Renderer))]
public class SheetPlayer : MonoBehaviour
{
    public int columns = 4;
    public int rows = 4;
    [Tooltip("Frames per second. 8 to 12 looks right.")]
    public float fps = 10f;

    static readonly string[] Names = { "_MainTex_ST", "_BaseMap_ST", "_BaseColorMap_ST" };   // Built-in, URP, HDRP
    MaterialPropertyBlock block;
    int shown = -1;

    void Update()
    {
        int frame = (int)(Time.time * fps) % (columns * rows);
        if (frame != shown) Show(frame);
    }

    // Frame 0 is the top left one, then left to right.
    public void Show(int frame)
    {
        shown = frame;
        if (block == null) block = new MaterialPropertyBlock();
        var target = GetComponent<Renderer>();
        target.GetPropertyBlock(block);
        var tiling = new Vector4(1f / columns, 1f / rows, (frame % columns) / (float)columns, 1f - (frame / columns + 1f) / rows);
        foreach (var n in Names) block.SetVector(n, tiling);
        target.SetPropertyBlock(block);
    }
}
