using UnityEngine;

/// <summary>Makes a light flicker. Put it on a Light (Mode: Realtime or Mixed).</summary>
[RequireComponent(typeof(Light))]
public class FlickerLight : MonoBehaviour
{
    public enum Kind { Pattern, Flame }

    public Kind kind = Kind.Pattern;
    [Tooltip("One letter after the other: a = off, m = normal, z = twice as bright.")]
    public string pattern = "mmmmmmamamammmmmmmmmamaaammmmaammmmmmmmm";
    public float lettersPerSecond = 10;
    [Range(0, 1), Tooltip("Flame only: 0 = steady, 1 = almost goes out.")]
    public float depth = 0.45f;
    [Tooltip("The glowing mesh of the lamp, if there is one. Its emission follows.")]
    public Renderer lamp;
    [Tooltip("A looping hum, if there is one. It cuts out with the light.")]
    public AudioSource hum;

    static readonly int Emission = Shader.PropertyToID("_EmissionColor");
    Light source;
    Material glow;
    Color glowColor;
    float intensity, volume, time;

    void Awake()
    {
        source = GetComponent<Light>();
        intensity = source.intensity;
        time = Random.value * 100;              // two lamps never blink together
        if (hum != null) volume = hum.volume;
        if (lamp == null) return;
        glow = lamp.material;                   // a copy: the other lamps keep theirs
        glowColor = glow.GetColor(Emission);
    }

    void Update()
    {
        time += Time.deltaTime;
        float k = kind == Kind.Flame ? Flame(time, depth) : Letter(pattern, time * lettersPerSecond);
        source.intensity = intensity * k;
        if (glow != null) glow.SetColor(Emission, glowColor * k);
        if (hum != null) hum.volume = volume * Mathf.Min(k, 1);
    }

    void OnDestroy()
    {
        if (glow != null) Destroy(glow);
    }

    /// <summary>The brightness of the letter at this place in the pattern: 0 for a, 1 for m, about 2 for z.</summary>
    public static float Letter(string text, float place)
    {
        if (string.IsNullOrEmpty(text)) return 1;
        return (char.ToLowerInvariant(text[(int)place % text.Length]) - 'a') / 12f;
    }

    /// <summary>Three waves that never line up look random, and cost nothing.</summary>
    public static float Flame(float t, float deep)
    {
        float wave = 0.5f * Mathf.Sin(t * 6.1f) + 0.3f * Mathf.Sin(t * 13.7f + 1) + 0.2f * Mathf.Sin(t * 29.3f + 2);
        return 1 - deep * (0.5f + 0.5f * wave);
    }
}
