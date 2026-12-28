using UnityEngine;

/// Day/night cycle for skies that come as day, dusk and night (Unity 2021.3 or newer, Built-in or URP).
/// 1. Put this on an empty GameObject.  2. Drop the 3 panoramas of one place in Day, Dusk and Night.  3. Press Play.
[ExecuteAlways]
public class DayNightSky : MonoBehaviour
{
    public Texture2D day, dusk, night;
    [Range(0, 24)] public float hour = 17;
    [Tooltip("Real minutes for one full day. 0 stops the clock: set 'hour' yourself, for example when the player finds a key.")]
    public float minutesPerDay = 4;
    [Tooltip("Off: smooth fade. On: old-school pixel dissolve between two skies.")]
    public bool ditherFade;
    [Tooltip("Hard pixels for the small PSX panoramas (1024 px wide or less). The 4K ones are always smooth.")]
    public bool pixelated = true;
    [Range(0, 360)] public float rotation;
    [Tooltip("Fog and ambient light take the colour of the horizon. Fog still has to be turned on in the Lighting window.")]
    public bool driveFogAndAmbient = true;
    [Tooltip("Ambient light at day, dusk and night.")] public Vector3 ambient = new Vector3(1f, 0.7f, 0.45f);
    [Tooltip("Optional: a directional light that dims with the sky.")] public Light sun;
    [Tooltip("Sun intensity at day, dusk and night.")] public Vector3 sunIntensity = new Vector3(1f, 0.4f, 0.05f);
    [HideInInspector] public Shader shader;   // kept here so that builds include it

    const float NightEnds = 5f, Dawn = 6.5f, DayStarts = 8f, DayEnds = 17f, Dusk = 18.5f, NightStarts = 20f;
    Material mat;
    readonly Color[] horizon = new Color[3];
    readonly Texture2D[] known = new Texture2D[3];

    /// 0 = day, 1 = dusk or dawn, 2 = night.
    public float Phase
    {
        get
        {
            if (hour < NightEnds || hour >= NightStarts) return 2;
            if (hour < Dawn) return 2 - Ease(NightEnds, Dawn);
            if (hour < DayStarts) return 1 - Ease(Dawn, DayStarts);
            if (hour < DayEnds) return 0;
            return hour < Dusk ? Ease(DayEnds, Dusk) : 1 + Ease(Dusk, NightStarts);
        }
    }

    public bool IsNight => Phase > 1.5f;

    float Ease(float a, float b) => Mathf.SmoothStep(0, 1, Mathf.InverseLerp(a, b, hour));

    void Reset() => shader = Shader.Find("Noham677/Day Night Sky");

    void OnEnable() => Apply();

    void Update()
    {
        if (Application.isPlaying && minutesPerDay > 0) hour = Mathf.Repeat(hour + Time.deltaTime * 24 / (minutesPerDay * 60), 24);
        Apply();
    }

    void OnDestroy()
    {
        if (mat == null) return;
        if (RenderSettings.skybox == mat) RenderSettings.skybox = null;
        if (Application.isPlaying) Destroy(mat); else DestroyImmediate(mat);
    }

    public void Apply()
    {
        if (shader == null) shader = Shader.Find("Noham677/Day Night Sky");
        if (shader == null || day == null || dusk == null || night == null) return;
        if (mat == null) mat = new Material(shader) { hideFlags = HideFlags.DontSave };
        if (RenderSettings.skybox != mat) RenderSettings.skybox = mat;
        Texture2D[] skies = { day, dusk, night };
        for (int n = 0; n < 3; n++)
            if (known[n] != skies[n]) { known[n] = skies[n]; horizon[n] = HorizonColour(skies[n]); }

        float p = Phase;
        mat.SetTexture("_Day", day);
        mat.SetTexture("_Dusk", dusk);
        mat.SetTexture("_Night", night);
        mat.SetFloat("_Phase", p);
        mat.SetFloat("_DitherFade", ditherFade ? 1 : 0);
        mat.SetFloat("_Pixelated", pixelated && day.width <= 1024 ? 1 : 0);
        mat.SetFloat("_Rotation", rotation);

        int i = p < 1 ? 0 : 1;
        float k = p - i;
        if (driveFogAndAmbient)
        {
            Color c = Color.Lerp(horizon[i], horizon[i + 1], k);
            RenderSettings.fogColor = c;
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
            RenderSettings.ambientLight = c * Mathf.Lerp(ambient[i], ambient[i + 1], k);
        }
        if (sun) sun.intensity = Mathf.Lerp(sunIntensity[i], sunIntensity[i + 1], k);
    }

    /// Average colour just above the horizon. Goes through the GPU, so the texture doesn't need Read/Write.
    static Color HorizonColour(Texture2D t)
    {
        var rt = RenderTexture.GetTemporary(64, 32, 0, RenderTextureFormat.ARGB32, RenderTextureReadWrite.sRGB);
        var before = RenderTexture.active;
        Graphics.Blit(t, rt);
        RenderTexture.active = rt;
        var px = new Texture2D(64, 1, TextureFormat.RGBA32, false);
        px.ReadPixels(new Rect(0, 17, 64, 1), 0, 0);
        RenderTexture.active = before;
        RenderTexture.ReleaseTemporary(rt);
        Color sum = Color.black;
        foreach (var c in px.GetPixels()) sum += c / 64f;
        if (Application.isPlaying) Destroy(px); else DestroyImmediate(px);
        sum.a = 1;
        return sum;
    }
}
