// PS1Lit.shader: vertices that snap, textures that warp, with your own lights, shadows and fog.
// Built-in render pipeline and URP. Free to use in any project.
Shader "PS1/Lit"
{
    Properties
    {
        [MainTexture] _MainTex ("Texture", 2D) = "white" {}
        [MainColor] _Color ("Tint", Color) = (1, 1, 1, 1)
        _Lines ("Snap to this many screen lines (0 = off)", Float) = 240
        _Warp ("Texture warp", Range(0, 1)) = 1
    }

    SubShader // URP
    {
        PackageRequirements { "com.unity.render-pipelines.universal": "12.0" }
        Tags { "RenderPipeline" = "UniversalPipeline" }

        HLSLINCLUDE
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
        TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
        CBUFFER_START(UnityPerMaterial)
            float4 _MainTex_ST;
            half4 _Color;
            float _Lines, _Warp;
        CBUFFER_END

        struct Attributes { float4 vertex : POSITION; float3 normal : NORMAL; float2 uv : TEXCOORD0; };
        struct Varyings { float4 clip : SV_POSITION; float3 uv : TEXCOORD0; float3 world : TEXCOORD1; float3 normal : TEXCOORD2; float fog : TEXCOORD3; };

        Varyings Vert(Attributes v)
        {
            Varyings o;
            o.world = TransformObjectToWorld(v.vertex.xyz);
            o.normal = TransformObjectToWorldNormal(v.normal);
            o.clip = TransformWorldToHClip(o.world);
            if (_Lines > 0 && o.clip.w > 0)
            {
                float2 grid = 0.5 * _Lines * float2(_ScreenParams.x / _ScreenParams.y, 1);
                o.clip.xy = round(o.clip.xy / o.clip.w * grid) / grid * o.clip.w;
            }
            float w = lerp(1, o.clip.w, _Warp); // cancels the perspective correction
            o.uv = float3(TRANSFORM_TEX(v.uv, _MainTex) * w, w);
            o.fog = ComputeFogFactor(o.clip.z);
            return o;
        }

        half4 Frag(Varyings i) : SV_Target
        {
            InputData d = (InputData)0;
            d.positionWS = i.world;
            d.normalWS = normalize(i.normal);
            d.viewDirectionWS = GetWorldSpaceNormalizeViewDir(i.world);
            d.shadowCoord = TransformWorldToShadowCoord(i.world);
            d.bakedGI = SampleSH(d.normalWS);
            d.normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(i.clip);
            d.shadowMask = 1;
            SurfaceData s = (SurfaceData)0;
            s.albedo = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.uv.xy / i.uv.z).rgb * _Color.rgb;
            s.occlusion = s.alpha = 1;
            half4 c = UniversalFragmentBlinnPhong(d, s);
            return half4(MixFog(c.rgb, i.fog), 1);
        }

        half4 Depth(Varyings i) : SV_Target { return 0; }
        half4 Normals(Varyings i) : SV_Target { return half4(normalize(i.normal), 0); }
        ENDHLSL

        Pass
        {
            Tags { "LightMode" = "UniversalForward" }
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile _ _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _FORWARD_PLUS
            #pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
            #pragma multi_compile_fragment _ _SHADOWS_SOFT
            #pragma multi_compile_fog
            ENDHLSL
        }
        Pass
        {
            Tags { "LightMode" = "DepthOnly" }
            ColorMask R
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Depth
            ENDHLSL
        }
        Pass
        {
            Tags { "LightMode" = "DepthNormals" }
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Normals
            ENDHLSL
        }
        UsePass "Universal Render Pipeline/Lit/ShadowCaster"
    }

    SubShader // Built-in
    {
        CGPROGRAM
        #pragma surface surf Lambert vertex:vert fullforwardshadows
        sampler2D _MainTex;
        float4 _MainTex_ST;
        fixed4 _Color;
        float _Lines, _Warp;
        struct Input { float3 packed; };

        void vert(inout appdata_full v, out Input o)
        {
            UNITY_INITIALIZE_OUTPUT(Input, o);
            float3 view = UnityObjectToViewPos(v.vertex);
            float depth = dot(UNITY_MATRIX_P[3], float4(view, 1));
            if (_Lines > 0 && depth > 0)
            {
                float2 zoom = float2(UNITY_MATRIX_P._m00, abs(UNITY_MATRIX_P._m11)) / depth;
                float2 grid = 0.5 * _Lines * float2(_ScreenParams.x / _ScreenParams.y, 1) * zoom;
                view.xy = round(view.xy * grid) / grid;
                v.vertex = mul(unity_WorldToObject, mul(UNITY_MATRIX_I_V, float4(view, 1)));
            }
            float w = lerp(1, depth, _Warp); // cancels the perspective correction
            o.packed = float3(TRANSFORM_TEX(v.texcoord, _MainTex) * w, w);
        }

        void surf(Input i, inout SurfaceOutput o)
        {
            o.Albedo = tex2D(_MainTex, i.packed.xy / i.packed.z).rgb * _Color.rgb;
        }
        ENDCG
    }
    Fallback "Diffuse"
}
