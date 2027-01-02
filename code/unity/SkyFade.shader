// Two panoramas (2:1 pictures) and a slider between them. Built-in pipeline and URP.
// With Blend at 0 it gives the same picture as Skybox/Panoramic, and it can also tilt the sky.
Shader "Skybox/Fade Two Panoramas"
{
    Properties
    {
        [NoScaleOffset] _MainTex ("Sky", 2D) = "grey" {}
        _Tint ("Tint", Color) = (.5, .5, .5, .5)
        [Gamma] _Exposure ("Exposure", Range(0, 8)) = 1
        _Rotation ("Rotation", Range(0, 360)) = 0
        [Space] [NoScaleOffset] _MainTex2 ("Second sky", 2D) = "grey" {}
        _Tint2 ("Tint", Color) = (.5, .5, .5, .5)
        [Gamma] _Exposure2 ("Exposure", Range(0, 8)) = 1
        _Rotation2 ("Rotation", Range(0, 360)) = 0
        [Space] _Blend ("Blend", Range(0, 1)) = 0
        _Tilt ("Tilt", Range(-180, 180)) = 0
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
            #include "UnityCG.cginc"

            sampler2D _MainTex, _MainTex2;
            half4 _MainTex_HDR, _MainTex2_HDR, _Tint, _Tint2;
            half _Exposure, _Exposure2, _Blend;
            float _Rotation, _Rotation2, _Tilt;

            struct v2f
            {
                float4 pos : SV_POSITION;
                float3 dir : TEXCOORD0;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            v2f vert(appdata_base v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
                o.pos = UnityObjectToClipPos(v.vertex);
                o.dir = v.vertex.xyz;
                return o;
            }

            float2 turn(float2 p, float degrees)
            {
                float s, c;
                sincos(radians(degrees), s, c);
                return float2(c * p.x + s * p.y, c * p.y - s * p.x);
            }

            half3 look(sampler2D sky, half4 hdr, float3 d, float rotation)
            {
                d.xz = turn(d.xz, rotation);
                float2 uv = float2(0.5 - atan2(d.z, d.x) / UNITY_TWO_PI, 1 - acos(d.y) / UNITY_PI);
                return DecodeHDR(tex2Dlod(sky, float4(uv, 0, 0)), hdr);      // mip 0: no line where the picture closes
            }

            half4 frag(v2f i) : SV_Target
            {
                float3 d = normalize(i.dir);
                d.yz = turn(d.yz, _Tilt);
                half3 a = look(_MainTex, _MainTex_HDR, d, _Rotation) * _Tint.rgb * _Exposure;
                half3 b = look(_MainTex2, _MainTex2_HDR, d, _Rotation2) * _Tint2.rgb * _Exposure2;
                return half4(lerp(a, b, _Blend) * unity_ColorSpaceDouble.rgb, 1);
            }
            ENDCG
        }
    }
}
