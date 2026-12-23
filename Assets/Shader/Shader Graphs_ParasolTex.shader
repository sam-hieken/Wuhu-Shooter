// Port of the original game's "ParasolTex" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/ParasolTex"
{
    Properties
    {
        Texture2D_a833e15407df4ed5829f77e7f9cf9f59 ("Texture2D", 2D) = "white" {}
        Color_d4d77538572c444aa24f87e8fdaeb5c0 ("Color", Color) = (1,0,0,1)
        Color_2fc8644ed7bd487a8a51db1def413c65 ("Color2", Color) = (1,1,1,1)
        Vector4_373a01363b1b4263b5759a835c9b013a ("TilingOffset", Vector) = (1,1,0,0)
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "Queue" = "Geometry" "RenderPipeline" = "UniversalPipeline" }

        Pass
        {
            Name "Universal Forward"
            Tags { "LightMode" = "UniversalForward" }
            Cull Back
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            
            #define CLIP_ALPHA(a)
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
            #pragma multi_compile_fragment _ _SHADOWS_SOFT
            #pragma multi_compile_fragment _ _SCREEN_SPACE_OCCLUSION
            #pragma multi_compile _ _CLUSTER_LIGHT_LOOP
            #pragma multi_compile _ LIGHTMAP_ON
            #pragma multi_compile _ DIRLIGHTMAP_COMBINED
            #pragma multi_compile _ LIGHTMAP_SHADOW_MIXING
            #pragma multi_compile _ SHADOWS_SHADOWMASK
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Fog.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Color_d4d77538572c444aa24f87e8fdaeb5c0;
    float4 Color_2fc8644ed7bd487a8a51db1def413c65;
    float4 Vector4_373a01363b1b4263b5759a835c9b013a;
CBUFFER_END
TEXTURE2D(Texture2D_a833e15407df4ed5829f77e7f9cf9f59); SAMPLER(samplerTexture2D_a833e15407df4ed5829f77e7f9cf9f59);
#define P_Texture2D Texture2D_a833e15407df4ed5829f77e7f9cf9f59
#define SAMPLE_Texture2D(uv) SAMPLE_TEXTURE2D(Texture2D_a833e15407df4ed5829f77e7f9cf9f59, samplerTexture2D_a833e15407df4ed5829f77e7f9cf9f59, uv)
#define P_Color Color_d4d77538572c444aa24f87e8fdaeb5c0
#define P_Color2 Color_2fc8644ed7bd487a8a51db1def413c65
#define P_TilingOffset Vector4_373a01363b1b4263b5759a835c9b013a

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float4 tex = SAMPLE_Texture2D(uv0 * P_TilingOffset.xy + P_TilingOffset.zw);
    s.albedo = lerp(tex.rgb, tex.rgb * P_Color.rgb, tex.a) * P_Color2.rgb;
    s.smoothness = 0.25;
}

struct Attributes
{
    float4 positionOS : POSITION;
    float3 normalOS   : NORMAL;
    float2 uv0        : TEXCOORD0;
    float2 uv1        : TEXCOORD1;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};

struct Varyings
{
    float4 positionCS : SV_POSITION;
    float2 uv0        : TEXCOORD0;
    float2 uv1        : TEXCOORD1;
    float3 positionWS : TEXCOORD2;
    float3 normalWS   : TEXCOORD3;
    float  fogFactor  : TEXCOORD4;
    DECLARE_LIGHTMAP_OR_SH(staticLightmapUV, vertexSH, 5);
    UNITY_VERTEX_INPUT_INSTANCE_ID
    UNITY_VERTEX_OUTPUT_STEREO
};

Varyings vert(Attributes v)
{
    Varyings o = (Varyings)0;
    UNITY_SETUP_INSTANCE_ID(v);
    UNITY_TRANSFER_INSTANCE_ID(v, o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    float3 positionOS = Displace(v.positionOS.xyz, v.uv0);
    o.positionWS = TransformObjectToWorld(positionOS);
    o.normalWS = TransformObjectToWorldNormal(v.normalOS);
#if defined(SHADOW_PASS)
    #if _CASTING_PUNCTUAL_LIGHT_SHADOW
        float3 lightDir = normalize(_LightPosition - o.positionWS);
    #else
        float3 lightDir = _LightDirection;
    #endif
    o.positionCS = ApplyShadowClamping(TransformWorldToHClip(ApplyShadowBias(o.positionWS, o.normalWS, lightDir)));
#else
    o.positionCS = TransformWorldToHClip(o.positionWS);
#endif
    o.uv0 = v.uv0;
    o.uv1 = v.uv1;
    o.fogFactor = ComputeFogFactor(o.positionCS.z);
    OUTPUT_LIGHTMAP_UV(v.uv1, unity_LightmapST, o.staticLightmapUV);
    OUTPUT_SH(o.normalWS, o.vertexSH);
    return o;
}

half4 frag(Varyings i) : SV_Target
{
    UNITY_SETUP_INSTANCE_ID(i);
    SurfaceData s = (SurfaceData)0;
    s.alpha = 1; s.occlusion = 1; s.normalTS = float3(0, 0, 1);
    Surface(i.uv0, i.uv1, i.positionWS, s);
    InputData d = (InputData)0;
    d.positionWS = i.positionWS;
    d.positionCS = i.positionCS;
    d.normalWS = normalize(i.normalWS);
    d.viewDirectionWS = GetWorldSpaceNormalizeViewDir(i.positionWS);
    d.shadowCoord = TransformWorldToShadowCoord(i.positionWS);
    d.fogCoord = InitializeInputDataFog(float4(i.positionWS, 1), i.fogFactor);
    d.bakedGI = SAMPLE_GI(i.staticLightmapUV, i.vertexSH, d.normalWS);
    d.normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(i.positionCS);
    d.shadowMask = SAMPLE_SHADOWMASK(i.staticLightmapUV);
    half4 c = UniversalFragmentPBR(d, s);
    c.rgb = MixFog(c.rgb, d.fogCoord);
    return c;
}
            ENDHLSL
        }

        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }
            Cull Back
            ColorMask 0
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            
            #define CLIP_ALPHA(a)
            #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW
            #define SHADOW_PASS
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            float3 _LightDirection;
            float3 _LightPosition;
CBUFFER_START(UnityPerMaterial)
    float4 Color_d4d77538572c444aa24f87e8fdaeb5c0;
    float4 Color_2fc8644ed7bd487a8a51db1def413c65;
    float4 Vector4_373a01363b1b4263b5759a835c9b013a;
CBUFFER_END
TEXTURE2D(Texture2D_a833e15407df4ed5829f77e7f9cf9f59); SAMPLER(samplerTexture2D_a833e15407df4ed5829f77e7f9cf9f59);
#define P_Texture2D Texture2D_a833e15407df4ed5829f77e7f9cf9f59
#define SAMPLE_Texture2D(uv) SAMPLE_TEXTURE2D(Texture2D_a833e15407df4ed5829f77e7f9cf9f59, samplerTexture2D_a833e15407df4ed5829f77e7f9cf9f59, uv)
#define P_Color Color_d4d77538572c444aa24f87e8fdaeb5c0
#define P_Color2 Color_2fc8644ed7bd487a8a51db1def413c65
#define P_TilingOffset Vector4_373a01363b1b4263b5759a835c9b013a

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float4 tex = SAMPLE_Texture2D(uv0 * P_TilingOffset.xy + P_TilingOffset.zw);
    s.albedo = lerp(tex.rgb, tex.rgb * P_Color.rgb, tex.a) * P_Color2.rgb;
    s.smoothness = 0.25;
}

struct Attributes
{
    float4 positionOS : POSITION;
    float3 normalOS   : NORMAL;
    float2 uv0        : TEXCOORD0;
    float2 uv1        : TEXCOORD1;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};

struct Varyings
{
    float4 positionCS : SV_POSITION;
    float2 uv0        : TEXCOORD0;
    float2 uv1        : TEXCOORD1;
    float3 positionWS : TEXCOORD2;
    float3 normalWS   : TEXCOORD3;
    float  fogFactor  : TEXCOORD4;
    DECLARE_LIGHTMAP_OR_SH(staticLightmapUV, vertexSH, 5);
    UNITY_VERTEX_INPUT_INSTANCE_ID
    UNITY_VERTEX_OUTPUT_STEREO
};

Varyings vert(Attributes v)
{
    Varyings o = (Varyings)0;
    UNITY_SETUP_INSTANCE_ID(v);
    UNITY_TRANSFER_INSTANCE_ID(v, o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    float3 positionOS = Displace(v.positionOS.xyz, v.uv0);
    o.positionWS = TransformObjectToWorld(positionOS);
    o.normalWS = TransformObjectToWorldNormal(v.normalOS);
#if defined(SHADOW_PASS)
    #if _CASTING_PUNCTUAL_LIGHT_SHADOW
        float3 lightDir = normalize(_LightPosition - o.positionWS);
    #else
        float3 lightDir = _LightDirection;
    #endif
    o.positionCS = ApplyShadowClamping(TransformWorldToHClip(ApplyShadowBias(o.positionWS, o.normalWS, lightDir)));
#else
    o.positionCS = TransformWorldToHClip(o.positionWS);
#endif
    o.uv0 = v.uv0;
    o.uv1 = v.uv1;
    o.fogFactor = ComputeFogFactor(o.positionCS.z);
    OUTPUT_LIGHTMAP_UV(v.uv1, unity_LightmapST, o.staticLightmapUV);
    OUTPUT_SH(o.normalWS, o.vertexSH);
    return o;
}

half4 frag(Varyings i) : SV_Target
{
    UNITY_SETUP_INSTANCE_ID(i);
    SurfaceData s = (SurfaceData)0;
    s.alpha = 1; s.occlusion = 1; s.normalTS = float3(0, 0, 1);
    Surface(i.uv0, i.uv1, i.positionWS, s);
    CLIP_ALPHA(s.alpha);
    return 0;
}
            ENDHLSL
        }

        Pass
        {
            Name "DepthOnly"
            Tags { "LightMode" = "DepthOnly" }
            Cull Back
            ColorMask R
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            
            #define CLIP_ALPHA(a)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Color_d4d77538572c444aa24f87e8fdaeb5c0;
    float4 Color_2fc8644ed7bd487a8a51db1def413c65;
    float4 Vector4_373a01363b1b4263b5759a835c9b013a;
CBUFFER_END
TEXTURE2D(Texture2D_a833e15407df4ed5829f77e7f9cf9f59); SAMPLER(samplerTexture2D_a833e15407df4ed5829f77e7f9cf9f59);
#define P_Texture2D Texture2D_a833e15407df4ed5829f77e7f9cf9f59
#define SAMPLE_Texture2D(uv) SAMPLE_TEXTURE2D(Texture2D_a833e15407df4ed5829f77e7f9cf9f59, samplerTexture2D_a833e15407df4ed5829f77e7f9cf9f59, uv)
#define P_Color Color_d4d77538572c444aa24f87e8fdaeb5c0
#define P_Color2 Color_2fc8644ed7bd487a8a51db1def413c65
#define P_TilingOffset Vector4_373a01363b1b4263b5759a835c9b013a

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float4 tex = SAMPLE_Texture2D(uv0 * P_TilingOffset.xy + P_TilingOffset.zw);
    s.albedo = lerp(tex.rgb, tex.rgb * P_Color.rgb, tex.a) * P_Color2.rgb;
    s.smoothness = 0.25;
}

struct Attributes
{
    float4 positionOS : POSITION;
    float3 normalOS   : NORMAL;
    float2 uv0        : TEXCOORD0;
    float2 uv1        : TEXCOORD1;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};

struct Varyings
{
    float4 positionCS : SV_POSITION;
    float2 uv0        : TEXCOORD0;
    float2 uv1        : TEXCOORD1;
    float3 positionWS : TEXCOORD2;
    float3 normalWS   : TEXCOORD3;
    float  fogFactor  : TEXCOORD4;
    DECLARE_LIGHTMAP_OR_SH(staticLightmapUV, vertexSH, 5);
    UNITY_VERTEX_INPUT_INSTANCE_ID
    UNITY_VERTEX_OUTPUT_STEREO
};

Varyings vert(Attributes v)
{
    Varyings o = (Varyings)0;
    UNITY_SETUP_INSTANCE_ID(v);
    UNITY_TRANSFER_INSTANCE_ID(v, o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    float3 positionOS = Displace(v.positionOS.xyz, v.uv0);
    o.positionWS = TransformObjectToWorld(positionOS);
    o.normalWS = TransformObjectToWorldNormal(v.normalOS);
#if defined(SHADOW_PASS)
    #if _CASTING_PUNCTUAL_LIGHT_SHADOW
        float3 lightDir = normalize(_LightPosition - o.positionWS);
    #else
        float3 lightDir = _LightDirection;
    #endif
    o.positionCS = ApplyShadowClamping(TransformWorldToHClip(ApplyShadowBias(o.positionWS, o.normalWS, lightDir)));
#else
    o.positionCS = TransformWorldToHClip(o.positionWS);
#endif
    o.uv0 = v.uv0;
    o.uv1 = v.uv1;
    o.fogFactor = ComputeFogFactor(o.positionCS.z);
    OUTPUT_LIGHTMAP_UV(v.uv1, unity_LightmapST, o.staticLightmapUV);
    OUTPUT_SH(o.normalWS, o.vertexSH);
    return o;
}

half4 frag(Varyings i) : SV_Target
{
    UNITY_SETUP_INSTANCE_ID(i);
    SurfaceData s = (SurfaceData)0;
    s.alpha = 1; s.occlusion = 1; s.normalTS = float3(0, 0, 1);
    Surface(i.uv0, i.uv1, i.positionWS, s);
    CLIP_ALPHA(s.alpha);
    return 0;
}
            ENDHLSL
        }

        Pass
        {
            Name "DepthNormals"
            Tags { "LightMode" = "DepthNormals" }
            Cull Back
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            
            #define CLIP_ALPHA(a)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Color_d4d77538572c444aa24f87e8fdaeb5c0;
    float4 Color_2fc8644ed7bd487a8a51db1def413c65;
    float4 Vector4_373a01363b1b4263b5759a835c9b013a;
CBUFFER_END
TEXTURE2D(Texture2D_a833e15407df4ed5829f77e7f9cf9f59); SAMPLER(samplerTexture2D_a833e15407df4ed5829f77e7f9cf9f59);
#define P_Texture2D Texture2D_a833e15407df4ed5829f77e7f9cf9f59
#define SAMPLE_Texture2D(uv) SAMPLE_TEXTURE2D(Texture2D_a833e15407df4ed5829f77e7f9cf9f59, samplerTexture2D_a833e15407df4ed5829f77e7f9cf9f59, uv)
#define P_Color Color_d4d77538572c444aa24f87e8fdaeb5c0
#define P_Color2 Color_2fc8644ed7bd487a8a51db1def413c65
#define P_TilingOffset Vector4_373a01363b1b4263b5759a835c9b013a

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float4 tex = SAMPLE_Texture2D(uv0 * P_TilingOffset.xy + P_TilingOffset.zw);
    s.albedo = lerp(tex.rgb, tex.rgb * P_Color.rgb, tex.a) * P_Color2.rgb;
    s.smoothness = 0.25;
}

struct Attributes
{
    float4 positionOS : POSITION;
    float3 normalOS   : NORMAL;
    float2 uv0        : TEXCOORD0;
    float2 uv1        : TEXCOORD1;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};

struct Varyings
{
    float4 positionCS : SV_POSITION;
    float2 uv0        : TEXCOORD0;
    float2 uv1        : TEXCOORD1;
    float3 positionWS : TEXCOORD2;
    float3 normalWS   : TEXCOORD3;
    float  fogFactor  : TEXCOORD4;
    DECLARE_LIGHTMAP_OR_SH(staticLightmapUV, vertexSH, 5);
    UNITY_VERTEX_INPUT_INSTANCE_ID
    UNITY_VERTEX_OUTPUT_STEREO
};

Varyings vert(Attributes v)
{
    Varyings o = (Varyings)0;
    UNITY_SETUP_INSTANCE_ID(v);
    UNITY_TRANSFER_INSTANCE_ID(v, o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    float3 positionOS = Displace(v.positionOS.xyz, v.uv0);
    o.positionWS = TransformObjectToWorld(positionOS);
    o.normalWS = TransformObjectToWorldNormal(v.normalOS);
#if defined(SHADOW_PASS)
    #if _CASTING_PUNCTUAL_LIGHT_SHADOW
        float3 lightDir = normalize(_LightPosition - o.positionWS);
    #else
        float3 lightDir = _LightDirection;
    #endif
    o.positionCS = ApplyShadowClamping(TransformWorldToHClip(ApplyShadowBias(o.positionWS, o.normalWS, lightDir)));
#else
    o.positionCS = TransformWorldToHClip(o.positionWS);
#endif
    o.uv0 = v.uv0;
    o.uv1 = v.uv1;
    o.fogFactor = ComputeFogFactor(o.positionCS.z);
    OUTPUT_LIGHTMAP_UV(v.uv1, unity_LightmapST, o.staticLightmapUV);
    OUTPUT_SH(o.normalWS, o.vertexSH);
    return o;
}

half4 frag(Varyings i) : SV_Target
{
    UNITY_SETUP_INSTANCE_ID(i);
    SurfaceData s = (SurfaceData)0;
    s.alpha = 1; s.occlusion = 1; s.normalTS = float3(0, 0, 1);
    Surface(i.uv0, i.uv1, i.positionWS, s);
    CLIP_ALPHA(s.alpha);
    return half4(normalize(i.normalWS), 0);
}
            ENDHLSL
        }
    }
    Fallback "Hidden/Universal Render Pipeline/FallbackError"
}
