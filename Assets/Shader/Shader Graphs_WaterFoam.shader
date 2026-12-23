// Port of the original game's "WaterFoam" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/WaterFoam"
{
    Properties
    {
        Texture2D_ceedf9617d8b4eebb1f6f502c7819557 ("Texture", 2D) = "white" {}
        Texture2D_e05e6c5045e941f191dc313e413ec7f4 ("Fader", 2D) = "white" {}
        Color_d3d26d1659234d64bddd015f1be3c5a6 ("Color", Color) = (1,1,1,1)
        Vector1_e8f991e1eb0b4e1fbe8ae873a59bda3d ("Alpha", Range(0, 1)) = 1
        Vector1_ef3f191656e248f5b6a9339bdb038cc4 ("TilingX", Float) = 1
        Vector1_09d412c513f749a6bf1b1b121c1ad086 ("TilingY", Float) = 1
        Vector1_f3284eb713674ea68a218632ecd380a1 ("SineX", Float) = 1
        Vector1_5bfc8aa9c9e14f2ba59536876e6d825c ("SineY", Float) = 1
        Vector1_6bb3c60ab70d42979fe469acb015bda8 ("SpeedX", Float) = 1
        Vector1_8519ca997e414176a03215cabc9a3b30 ("SpeedY", Float) = 1
        Vector1_f019a7269c8e4e4484b324e12742155d ("OffsetX", Float) = 0
        Vector1_3812d3ac13ec48069f46d5d718cd8d09 ("OffsetY", Float) = 0
    }
    SubShader
    {
        Tags { "RenderType" = "Transparent" "Queue" = "Transparent" "RenderPipeline" = "UniversalPipeline" }

        Pass
        {
            Name "Universal Forward"
            Tags { "LightMode" = "UniversalForward" }
            Cull Back
            Blend SrcAlpha OneMinusSrcAlpha, One OneMinusSrcAlpha
            ZWrite Off
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #define _SURFACE_TYPE_TRANSPARENT 1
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
    float4 Color_d3d26d1659234d64bddd015f1be3c5a6;
    float Vector1_e8f991e1eb0b4e1fbe8ae873a59bda3d;
    float Vector1_ef3f191656e248f5b6a9339bdb038cc4;
    float Vector1_09d412c513f749a6bf1b1b121c1ad086;
    float Vector1_f3284eb713674ea68a218632ecd380a1;
    float Vector1_5bfc8aa9c9e14f2ba59536876e6d825c;
    float Vector1_6bb3c60ab70d42979fe469acb015bda8;
    float Vector1_8519ca997e414176a03215cabc9a3b30;
    float Vector1_f019a7269c8e4e4484b324e12742155d;
    float Vector1_3812d3ac13ec48069f46d5d718cd8d09;
CBUFFER_END
TEXTURE2D(Texture2D_ceedf9617d8b4eebb1f6f502c7819557); SAMPLER(samplerTexture2D_ceedf9617d8b4eebb1f6f502c7819557);
TEXTURE2D(Texture2D_e05e6c5045e941f191dc313e413ec7f4); SAMPLER(samplerTexture2D_e05e6c5045e941f191dc313e413ec7f4);
#define P_Texture Texture2D_ceedf9617d8b4eebb1f6f502c7819557
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_ceedf9617d8b4eebb1f6f502c7819557, samplerTexture2D_ceedf9617d8b4eebb1f6f502c7819557, uv)
#define P_Fader Texture2D_e05e6c5045e941f191dc313e413ec7f4
#define SAMPLE_Fader(uv) SAMPLE_TEXTURE2D(Texture2D_e05e6c5045e941f191dc313e413ec7f4, samplerTexture2D_e05e6c5045e941f191dc313e413ec7f4, uv)
#define P_Color Color_d3d26d1659234d64bddd015f1be3c5a6
#define P_Alpha Vector1_e8f991e1eb0b4e1fbe8ae873a59bda3d
#define P_TilingX Vector1_ef3f191656e248f5b6a9339bdb038cc4
#define P_TilingY Vector1_09d412c513f749a6bf1b1b121c1ad086
#define P_SineX Vector1_f3284eb713674ea68a218632ecd380a1
#define P_SineY Vector1_5bfc8aa9c9e14f2ba59536876e6d825c
#define P_SpeedX Vector1_6bb3c60ab70d42979fe469acb015bda8
#define P_SpeedY Vector1_8519ca997e414176a03215cabc9a3b30
#define P_OffsetX Vector1_f019a7269c8e4e4484b324e12742155d
#define P_OffsetY Vector1_3812d3ac13ec48069f46d5d718cd8d09

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float2 wobble = sin(_TimeParameters.z * float2(P_SpeedX, P_SpeedY));
    float2 scale = float2(P_TilingX, P_TilingY) + wobble * float2(P_SineX, P_SineY);
    float4 tex = SAMPLE_Texture(uv0 * scale + float2(P_OffsetX, P_OffsetY));
    s.albedo = tex.rgb * P_Color.rgb;
    s.alpha = saturate((tex.a - (1 - SAMPLE_Fader(uv0).a)) * P_Alpha);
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
            #define _SURFACE_TYPE_TRANSPARENT 1
            #define CLIP_ALPHA(a)
            #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW
            #define SHADOW_PASS
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            float3 _LightDirection;
            float3 _LightPosition;
CBUFFER_START(UnityPerMaterial)
    float4 Color_d3d26d1659234d64bddd015f1be3c5a6;
    float Vector1_e8f991e1eb0b4e1fbe8ae873a59bda3d;
    float Vector1_ef3f191656e248f5b6a9339bdb038cc4;
    float Vector1_09d412c513f749a6bf1b1b121c1ad086;
    float Vector1_f3284eb713674ea68a218632ecd380a1;
    float Vector1_5bfc8aa9c9e14f2ba59536876e6d825c;
    float Vector1_6bb3c60ab70d42979fe469acb015bda8;
    float Vector1_8519ca997e414176a03215cabc9a3b30;
    float Vector1_f019a7269c8e4e4484b324e12742155d;
    float Vector1_3812d3ac13ec48069f46d5d718cd8d09;
CBUFFER_END
TEXTURE2D(Texture2D_ceedf9617d8b4eebb1f6f502c7819557); SAMPLER(samplerTexture2D_ceedf9617d8b4eebb1f6f502c7819557);
TEXTURE2D(Texture2D_e05e6c5045e941f191dc313e413ec7f4); SAMPLER(samplerTexture2D_e05e6c5045e941f191dc313e413ec7f4);
#define P_Texture Texture2D_ceedf9617d8b4eebb1f6f502c7819557
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_ceedf9617d8b4eebb1f6f502c7819557, samplerTexture2D_ceedf9617d8b4eebb1f6f502c7819557, uv)
#define P_Fader Texture2D_e05e6c5045e941f191dc313e413ec7f4
#define SAMPLE_Fader(uv) SAMPLE_TEXTURE2D(Texture2D_e05e6c5045e941f191dc313e413ec7f4, samplerTexture2D_e05e6c5045e941f191dc313e413ec7f4, uv)
#define P_Color Color_d3d26d1659234d64bddd015f1be3c5a6
#define P_Alpha Vector1_e8f991e1eb0b4e1fbe8ae873a59bda3d
#define P_TilingX Vector1_ef3f191656e248f5b6a9339bdb038cc4
#define P_TilingY Vector1_09d412c513f749a6bf1b1b121c1ad086
#define P_SineX Vector1_f3284eb713674ea68a218632ecd380a1
#define P_SineY Vector1_5bfc8aa9c9e14f2ba59536876e6d825c
#define P_SpeedX Vector1_6bb3c60ab70d42979fe469acb015bda8
#define P_SpeedY Vector1_8519ca997e414176a03215cabc9a3b30
#define P_OffsetX Vector1_f019a7269c8e4e4484b324e12742155d
#define P_OffsetY Vector1_3812d3ac13ec48069f46d5d718cd8d09

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float2 wobble = sin(_TimeParameters.z * float2(P_SpeedX, P_SpeedY));
    float2 scale = float2(P_TilingX, P_TilingY) + wobble * float2(P_SineX, P_SineY);
    float4 tex = SAMPLE_Texture(uv0 * scale + float2(P_OffsetX, P_OffsetY));
    s.albedo = tex.rgb * P_Color.rgb;
    s.alpha = saturate((tex.a - (1 - SAMPLE_Fader(uv0).a)) * P_Alpha);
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
    }
    Fallback "Hidden/Universal Render Pipeline/FallbackError"
}
