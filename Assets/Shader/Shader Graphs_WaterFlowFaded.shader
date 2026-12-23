// Port of the original game's "WaterFlowFaded" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/WaterFlowFaded"
{
    Properties
    {
        Texture2D_5a9864c302ba4bfd8a5112915c9ebb19 ("Texture1", 2D) = "white" {}
        Texture2D_9080f28d9b3c4836ab1b61af01a0f72c ("Texture2", 2D) = "white" {}
        Texture2D_3366f3e7939b4284a46b334e625d30b2 ("Fader", 2D) = "white" {}
        Color_1192fd8fd7954784910b675b4766a661 ("Color", Color) = (1,1,1,1)
        Vector2_94598e2bf7864e3485cada31f3f3bdb0 ("Tiling1", Vector) = (1,1,0,0)
        Vector2_915defa472704459b56c80819ed17446 ("Tiling2", Vector) = (1,1,0,0)
        Vector2_418b9a103e1a4a1aa34540e533818a5a ("FaderTiling", Vector) = (1,1,0,0)
        Vector2_b468b86a4c5542af814c748b6369ba0d ("Offset1", Vector) = (0,0,0,0)
        Vector2_c7969ff8a97b4f6dbbf3ca06a826c3e3 ("Offset2", Vector) = (0,0,0,0)
        Vector2_6c01832b4ad14f3385fb5a26c85f2c45 ("FaderOffset", Vector) = (0,0,0,0)
        Vector1_9cbff9b5ca114dbc86eb42e3fc1e5d47 ("XSpeed1", Float) = 0
        Vector1_0ec5bf49e2c34ae5a72df6bb7071f2dc ("YSpeed1", Float) = 0
        Vector1_2ad865a7d1f646d796d0269a764cd559 ("XSpeed2", Float) = 0
        Vector1_43422925271545f997480c4ce5d348ac ("YSpeed2", Float) = 0
        Vector1_02f0f4cd9f41425cacd55ce9a6b72ea7 ("Alpha1", Range(0, 1)) = 1
        Vector1_52ff48f54e0a49c48c63bc61bec5057e ("Alpha2", Range(0, 1)) = 1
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
    float4 Color_1192fd8fd7954784910b675b4766a661;
    float4 Vector2_94598e2bf7864e3485cada31f3f3bdb0;
    float4 Vector2_915defa472704459b56c80819ed17446;
    float4 Vector2_418b9a103e1a4a1aa34540e533818a5a;
    float4 Vector2_b468b86a4c5542af814c748b6369ba0d;
    float4 Vector2_c7969ff8a97b4f6dbbf3ca06a826c3e3;
    float4 Vector2_6c01832b4ad14f3385fb5a26c85f2c45;
    float Vector1_9cbff9b5ca114dbc86eb42e3fc1e5d47;
    float Vector1_0ec5bf49e2c34ae5a72df6bb7071f2dc;
    float Vector1_2ad865a7d1f646d796d0269a764cd559;
    float Vector1_43422925271545f997480c4ce5d348ac;
    float Vector1_02f0f4cd9f41425cacd55ce9a6b72ea7;
    float Vector1_52ff48f54e0a49c48c63bc61bec5057e;
CBUFFER_END
TEXTURE2D(Texture2D_5a9864c302ba4bfd8a5112915c9ebb19); SAMPLER(samplerTexture2D_5a9864c302ba4bfd8a5112915c9ebb19);
TEXTURE2D(Texture2D_9080f28d9b3c4836ab1b61af01a0f72c); SAMPLER(samplerTexture2D_9080f28d9b3c4836ab1b61af01a0f72c);
TEXTURE2D(Texture2D_3366f3e7939b4284a46b334e625d30b2); SAMPLER(samplerTexture2D_3366f3e7939b4284a46b334e625d30b2);
#define P_Texture1 Texture2D_5a9864c302ba4bfd8a5112915c9ebb19
#define SAMPLE_Texture1(uv) SAMPLE_TEXTURE2D(Texture2D_5a9864c302ba4bfd8a5112915c9ebb19, samplerTexture2D_5a9864c302ba4bfd8a5112915c9ebb19, uv)
#define P_Texture2 Texture2D_9080f28d9b3c4836ab1b61af01a0f72c
#define SAMPLE_Texture2(uv) SAMPLE_TEXTURE2D(Texture2D_9080f28d9b3c4836ab1b61af01a0f72c, samplerTexture2D_9080f28d9b3c4836ab1b61af01a0f72c, uv)
#define P_Fader Texture2D_3366f3e7939b4284a46b334e625d30b2
#define SAMPLE_Fader(uv) SAMPLE_TEXTURE2D(Texture2D_3366f3e7939b4284a46b334e625d30b2, samplerTexture2D_3366f3e7939b4284a46b334e625d30b2, uv)
#define P_Color Color_1192fd8fd7954784910b675b4766a661
#define P_Tiling1 Vector2_94598e2bf7864e3485cada31f3f3bdb0
#define P_Tiling2 Vector2_915defa472704459b56c80819ed17446
#define P_FaderTiling Vector2_418b9a103e1a4a1aa34540e533818a5a
#define P_Offset1 Vector2_b468b86a4c5542af814c748b6369ba0d
#define P_Offset2 Vector2_c7969ff8a97b4f6dbbf3ca06a826c3e3
#define P_FaderOffset Vector2_6c01832b4ad14f3385fb5a26c85f2c45
#define P_XSpeed1 Vector1_9cbff9b5ca114dbc86eb42e3fc1e5d47
#define P_YSpeed1 Vector1_0ec5bf49e2c34ae5a72df6bb7071f2dc
#define P_XSpeed2 Vector1_2ad865a7d1f646d796d0269a764cd559
#define P_YSpeed2 Vector1_43422925271545f997480c4ce5d348ac
#define P_Alpha1 Vector1_02f0f4cd9f41425cacd55ce9a6b72ea7
#define P_Alpha2 Vector1_52ff48f54e0a49c48c63bc61bec5057e

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float4 a = SAMPLE_Texture1(uv0 * P_Tiling1.xy + P_Offset1.xy + _TimeParameters.x * float2(P_XSpeed1, P_YSpeed1));
    float4 b = SAMPLE_Texture2(uv0 * P_Tiling2.xy + P_Offset2.xy + _TimeParameters.x * float2(P_XSpeed2, P_YSpeed2));
    s.albedo = (a.rgb + b.rgb) * P_Color.rgb;
    s.alpha = saturate((a.a * P_Alpha1 + b.a * P_Alpha2) * SAMPLE_Fader(uv0 * P_FaderTiling.xy + P_FaderOffset.xy).a);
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
    float4 Color_1192fd8fd7954784910b675b4766a661;
    float4 Vector2_94598e2bf7864e3485cada31f3f3bdb0;
    float4 Vector2_915defa472704459b56c80819ed17446;
    float4 Vector2_418b9a103e1a4a1aa34540e533818a5a;
    float4 Vector2_b468b86a4c5542af814c748b6369ba0d;
    float4 Vector2_c7969ff8a97b4f6dbbf3ca06a826c3e3;
    float4 Vector2_6c01832b4ad14f3385fb5a26c85f2c45;
    float Vector1_9cbff9b5ca114dbc86eb42e3fc1e5d47;
    float Vector1_0ec5bf49e2c34ae5a72df6bb7071f2dc;
    float Vector1_2ad865a7d1f646d796d0269a764cd559;
    float Vector1_43422925271545f997480c4ce5d348ac;
    float Vector1_02f0f4cd9f41425cacd55ce9a6b72ea7;
    float Vector1_52ff48f54e0a49c48c63bc61bec5057e;
CBUFFER_END
TEXTURE2D(Texture2D_5a9864c302ba4bfd8a5112915c9ebb19); SAMPLER(samplerTexture2D_5a9864c302ba4bfd8a5112915c9ebb19);
TEXTURE2D(Texture2D_9080f28d9b3c4836ab1b61af01a0f72c); SAMPLER(samplerTexture2D_9080f28d9b3c4836ab1b61af01a0f72c);
TEXTURE2D(Texture2D_3366f3e7939b4284a46b334e625d30b2); SAMPLER(samplerTexture2D_3366f3e7939b4284a46b334e625d30b2);
#define P_Texture1 Texture2D_5a9864c302ba4bfd8a5112915c9ebb19
#define SAMPLE_Texture1(uv) SAMPLE_TEXTURE2D(Texture2D_5a9864c302ba4bfd8a5112915c9ebb19, samplerTexture2D_5a9864c302ba4bfd8a5112915c9ebb19, uv)
#define P_Texture2 Texture2D_9080f28d9b3c4836ab1b61af01a0f72c
#define SAMPLE_Texture2(uv) SAMPLE_TEXTURE2D(Texture2D_9080f28d9b3c4836ab1b61af01a0f72c, samplerTexture2D_9080f28d9b3c4836ab1b61af01a0f72c, uv)
#define P_Fader Texture2D_3366f3e7939b4284a46b334e625d30b2
#define SAMPLE_Fader(uv) SAMPLE_TEXTURE2D(Texture2D_3366f3e7939b4284a46b334e625d30b2, samplerTexture2D_3366f3e7939b4284a46b334e625d30b2, uv)
#define P_Color Color_1192fd8fd7954784910b675b4766a661
#define P_Tiling1 Vector2_94598e2bf7864e3485cada31f3f3bdb0
#define P_Tiling2 Vector2_915defa472704459b56c80819ed17446
#define P_FaderTiling Vector2_418b9a103e1a4a1aa34540e533818a5a
#define P_Offset1 Vector2_b468b86a4c5542af814c748b6369ba0d
#define P_Offset2 Vector2_c7969ff8a97b4f6dbbf3ca06a826c3e3
#define P_FaderOffset Vector2_6c01832b4ad14f3385fb5a26c85f2c45
#define P_XSpeed1 Vector1_9cbff9b5ca114dbc86eb42e3fc1e5d47
#define P_YSpeed1 Vector1_0ec5bf49e2c34ae5a72df6bb7071f2dc
#define P_XSpeed2 Vector1_2ad865a7d1f646d796d0269a764cd559
#define P_YSpeed2 Vector1_43422925271545f997480c4ce5d348ac
#define P_Alpha1 Vector1_02f0f4cd9f41425cacd55ce9a6b72ea7
#define P_Alpha2 Vector1_52ff48f54e0a49c48c63bc61bec5057e

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float4 a = SAMPLE_Texture1(uv0 * P_Tiling1.xy + P_Offset1.xy + _TimeParameters.x * float2(P_XSpeed1, P_YSpeed1));
    float4 b = SAMPLE_Texture2(uv0 * P_Tiling2.xy + P_Offset2.xy + _TimeParameters.x * float2(P_XSpeed2, P_YSpeed2));
    s.albedo = (a.rgb + b.rgb) * P_Color.rgb;
    s.alpha = saturate((a.a * P_Alpha1 + b.a * P_Alpha2) * SAMPLE_Fader(uv0 * P_FaderTiling.xy + P_FaderOffset.xy).a);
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
