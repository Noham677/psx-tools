using System.Collections;
using UnityEngine;

/// <summary>Changes, turns and fades the skybox of the scene. Put one of these in the scene.</summary>
public class SkySwitcher : MonoBehaviour
{
    [Tooltip("Degrees per second. 0: the sky stands still.")]
    public float turn = 0.5f;
    [Tooltip("SkyFade.shader. Only used by Fade.")]
    public Shader fadeShader;

    Material sky;           // a copy: the material in your project is never touched
    float start, spin;      // the rotation of the material, and what we added to it
    Material goal;          // where a running fade is going
    Coroutine job;

    void Awake()
    {
        Use(RenderSettings.skybox);
    }

    void Update()
    {
        spin = Mathf.Repeat(spin + turn * Time.deltaTime, 360);
        if (sky != null && sky.HasProperty("_Rotation")) sky.SetFloat("_Rotation", Mathf.Repeat(start + spin, 360));
    }

    void OnDestroy()
    {
        if (sky != null) Destroy(sky);
    }

    /// <summary>A cut. Works with every skybox material.</summary>
    public void Change(Material next)
    {
        Stop();
        Use(next);
        DynamicGI.UpdateEnvironment();
    }

    /// <summary>Down to black, then up with the new sky. Works with every skybox shader of Unity.</summary>
    public void FadeThroughBlack(Material next, float seconds = 2)
    {
        Stop();
        if (sky == null) Change(next);
        else job = StartCoroutine(ThroughBlack(next, seconds / 2));
    }

    /// <summary>One sky melts into the other. Both materials use Skybox/Panoramic; any other goes through black.</summary>
    public void Fade(Material next, float seconds = 4)
    {
        Stop();
        if (fadeShader == null || sky == null || !sky.HasProperty("_MainTex") || !next.HasProperty("_MainTex")) FadeThroughBlack(next, seconds);
        else job = StartCoroutine(Melt(next, seconds));
    }

    void Stop()
    {
        if (job != null) StopCoroutine(job);
        if (goal != null) Use(goal);        // a fade that is cut short jumps to its end
        goal = null;
    }

    void Use(Material m)
    {
        if (m == null) return;
        if (sky != null) Destroy(sky);
        sky = new Material(m);
        start = sky.HasProperty("_Rotation") ? sky.GetFloat("_Rotation") : 0;
        if (sky.HasProperty("_Rotation")) sky.SetFloat("_Rotation", Mathf.Repeat(start + spin, 360));
        RenderSettings.skybox = sky;
    }

    IEnumerator ThroughBlack(Material next, float seconds)
    {
        goal = next;
        float from = sky.GetFloat("_Exposure"), to = next.GetFloat("_Exposure");
        for (float t = 0; t < 1; t += Time.deltaTime / seconds)
        {
            sky.SetFloat("_Exposure", Mathf.Lerp(from, 0, t));
            yield return null;
        }
        Use(next);
        for (float t = 0; t < 1; t += Time.deltaTime / seconds)
        {
            sky.SetFloat("_Exposure", Mathf.Lerp(0, to, t));
            yield return null;
        }
        sky.SetFloat("_Exposure", to);
        goal = null;
        DynamicGI.UpdateEnvironment();
    }

    IEnumerator Melt(Material next, float seconds)
    {
        goal = next;
        var both = new Material(fadeShader);
        both.SetTexture("_MainTex", sky.GetTexture("_MainTex"));
        both.SetColor("_Tint", sky.GetColor("_Tint"));
        both.SetFloat("_Exposure", sky.GetFloat("_Exposure"));
        both.SetTexture("_MainTex2", next.GetTexture("_MainTex"));
        both.SetColor("_Tint2", next.GetColor("_Tint"));
        both.SetFloat("_Exposure2", next.GetFloat("_Exposure"));
        both.SetFloat("_Rotation", sky.GetFloat("_Rotation"));
        Destroy(sky);
        sky = both;
        RenderSettings.skybox = both;

        float second = next.GetFloat("_Rotation"), light = 0;
        for (float t = 0; t < 1; t += Time.deltaTime / seconds)
        {
            both.SetFloat("_Blend", Mathf.SmoothStep(0, 1, t));
            both.SetFloat("_Rotation2", Mathf.Repeat(second + spin, 360));
            if (t > light)          // the ambient light follows in ten steps, not on every frame
            {
                DynamicGI.UpdateEnvironment();
                light += 0.1f;
            }
            yield return null;
        }
        Use(next);
        goal = null;
        DynamicGI.UpdateEnvironment();
    }
}
