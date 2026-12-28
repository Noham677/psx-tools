// Day, dusk and night panoramas of one place, blended. _Phase: 0 = day, 1 = dusk, 2 = night.
// DayNightSky.cs drives it. Works in the Built-in pipeline and in URP (skybox materials are shared by both).
Shader "Noham677/Day Night Sky"
{
    Properties
    {
        [NoScaleOffset] _Day ("Day panorama", 2D) = "grey" {}
        [NoScaleOffset] _Dusk ("Dusk panorama", 2D) = "grey" {}
        [NoScaleOffset] _Night ("Night panorama", 2D) = "black" {}
        _Phase ("Phase (0 day, 1 dusk, 2 night)", Range(0, 2)) = 0
        [Toggle] _DitherFade ("Pixel dissolve", Float) = 0
        [Toggle] _Pixelated ("Hard pixels", Float) = 1
        _Rotation ("Rotation", Range(0, 360)) = 0
        _Exposure ("Brightness", Range(0, 4)) = 1
    }
    SubShader
    {
        Tags { "Queue" = "Background" "RenderType" = "Background" "PreviewType" = "Skybox" }
        Cull Off ZWrite Off
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"

            sampler2D _Day, _Dusk, _Night;
            float4 _Day_TexelSize;
            float _Phase, _DitherFade, _Pixelated, _Rotation, _Exposure;

            struct v2f { float4 pos : SV_POSITION; float3 dir : TEXCOORD0; };

            v2f vert (appdata_base v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.dir = v.vertex.xyz;
                return o;
            }

            float bayer (float2 p)   // 4x4 ordered dither, 0..1
            {
                static const float m[16] = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 };
                p = fmod(p, 4);
                return (m[(int)p.y * 4 + (int)p.x] + 0.5) / 16;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float3 d = normalize(i.dir);
                float2 uv = float2(0.5 + atan2(d.x, d.z) / UNITY_TWO_PI + _Rotation / 360, 0.5 + asin(d.y) / UNITY_PI);
                uv.x = frac(uv.x);
                float2 size = _Day_TexelSize.zw;
                float2 cell = floor(uv * size);
                if (_Pixelated > 0.5) uv = (cell + 0.5) / size;   // texel centres: no blur, whatever the import settings
                float4 at = float4(uv, 0, 0);                     // mip 0: no line where the two edges meet
                float k = _Phase < 1 ? _Phase : _Phase - 1;
                if (_DitherFade > 0.5) k = step(bayer(cell), k);
                float3 a = _Phase < 1 ? tex2Dlod(_Day, at).rgb : tex2Dlod(_Dusk, at).rgb;
                float3 b = _Phase < 1 ? tex2Dlod(_Dusk, at).rgb : tex2Dlod(_Night, at).rgb;
                return fixed4(lerp(a, b, k) * _Exposure, 1);
            }
            ENDCG
        }
    }
    Fallback Off
}
