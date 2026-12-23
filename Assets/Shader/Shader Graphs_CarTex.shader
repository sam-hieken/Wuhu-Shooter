// Port of the original game's "CarTex" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/CarTex"
{
    Properties
    {
        Texture2D_525862af08b541f6a0203012b9129428 ("Texture", 2D) = "white" {}
        Texture2D_38057d2429cb4a43967f823b65b70d27 ("ColorTexture", 2D) = "white" {}
        Color_fbe4d3412e9b40b98393fcc245dc8a38 ("Color", Color) = (1,1,1,1)
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "Queue" = "AlphaTest" "RenderPipeline" = "UniversalPipeline" }

        Pass
        {
            Name "Universal Forward"
            Tags { "LightMode" = "UniversalForward" }
            Cull Off
            AlphaToMask On
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #define _ALPHATEST_ON 1
            #define CLIP_ALPHA(a) clip((a) - 0.5)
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
    float4 Color_fbe4d3412e9b40b98393fcc245dc8a38;
CBUFFER_END
TEXTURE2D(Texture2D_525862af08b541f6a0203012b9129428); SAMPLER(samplerTexture2D_525862af08b541f6a0203012b9129428);
TEXTURE2D(Texture2D_38057d2429cb4a43967f823b65b70d27); SAMPLER(samplerTexture2D_38057d2429cb4a43967f823b65b70d27);
#define P_Texture Texture2D_525862af08b541f6a0203012b9129428
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_525862af08b541f6a0203012b9129428, samplerTexture2D_525862af08b541f6a0203012b9129428, uv)
#define P_ColorTexture Texture2D_38057d2429cb4a43967f823b65b70d27
#define SAMPLE_ColorTexture(uv) SAMPLE_TEXTURE2D(Texture2D_38057d2429cb4a43967f823b65b70d27, samplerTexture2D_38057d2429cb4a43967f823b65b70d27, uv)
#define P_Color Color_fbe4d3412e9b40b98393fcc245dc8a38

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float2 uv = uv0 * 2 + float2(0, 1);
    float4 tex = SAMPLE_Texture(uv);
    s.albedo = lerp(tex.rgb, tex.rgb * P_Color.rgb, SAMPLE_ColorTexture(uv).r);
    s.alpha = tex.a;
    s.smoothness = 0.5;
    clip(s.alpha - 0.5);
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
            Cull Off
            ColorMask 0
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #define _ALPHATEST_ON 1
            #define CLIP_ALPHA(a) clip((a) - 0.5)
            #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW
            #define SHADOW_PASS
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            float3 _LightDirection;
            float3 _LightPosition;
CBUFFER_START(UnityPerMaterial)
    float4 Color_fbe4d3412e9b40b98393fcc245dc8a38;
CBUFFER_END
TEXTURE2D(Texture2D_525862af08b541f6a0203012b9129428); SAMPLER(samplerTexture2D_525862af08b541f6a0203012b9129428);
TEXTURE2D(Texture2D_38057d2429cb4a43967f823b65b70d27); SAMPLER(samplerTexture2D_38057d2429cb4a43967f823b65b70d27);
#define P_Texture Texture2D_525862af08b541f6a0203012b9129428
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_525862af08b541f6a0203012b9129428, samplerTexture2D_525862af08b541f6a0203012b9129428, uv)
#define P_ColorTexture Texture2D_38057d2429cb4a43967f823b65b70d27
#define SAMPLE_ColorTexture(uv) SAMPLE_TEXTURE2D(Texture2D_38057d2429cb4a43967f823b65b70d27, samplerTexture2D_38057d2429cb4a43967f823b65b70d27, uv)
#define P_Color Color_fbe4d3412e9b40b98393fcc245dc8a38

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float2 uv = uv0 * 2 + float2(0, 1);
    float4 tex = SAMPLE_Texture(uv);
    s.albedo = lerp(tex.rgb, tex.rgb * P_Color.rgb, SAMPLE_ColorTexture(uv).r);
    s.alpha = tex.a;
    s.smoothness = 0.5;
    clip(s.alpha - 0.5);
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
            Cull Off
            ColorMask R
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #define _ALPHATEST_ON 1
            #define CLIP_ALPHA(a) clip((a) - 0.5)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Color_fbe4d3412e9b40b98393fcc245dc8a38;
CBUFFER_END
TEXTURE2D(Texture2D_525862af08b541f6a0203012b9129428); SAMPLER(samplerTexture2D_525862af08b541f6a0203012b9129428);
TEXTURE2D(Texture2D_38057d2429cb4a43967f823b65b70d27); SAMPLER(samplerTexture2D_38057d2429cb4a43967f823b65b70d27);
#define P_Texture Texture2D_525862af08b541f6a0203012b9129428
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_525862af08b541f6a0203012b9129428, samplerTexture2D_525862af08b541f6a0203012b9129428, uv)
#define P_ColorTexture Texture2D_38057d2429cb4a43967f823b65b70d27
#define SAMPLE_ColorTexture(uv) SAMPLE_TEXTURE2D(Texture2D_38057d2429cb4a43967f823b65b70d27, samplerTexture2D_38057d2429cb4a43967f823b65b70d27, uv)
#define P_Color Color_fbe4d3412e9b40b98393fcc245dc8a38

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float2 uv = uv0 * 2 + float2(0, 1);
    float4 tex = SAMPLE_Texture(uv);
    s.albedo = lerp(tex.rgb, tex.rgb * P_Color.rgb, SAMPLE_ColorTexture(uv).r);
    s.alpha = tex.a;
    s.smoothness = 0.5;
    clip(s.alpha - 0.5);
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
            Cull Off
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #define _ALPHATEST_ON 1
            #define CLIP_ALPHA(a) clip((a) - 0.5)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Color_fbe4d3412e9b40b98393fcc245dc8a38;
CBUFFER_END
TEXTURE2D(Texture2D_525862af08b541f6a0203012b9129428); SAMPLER(samplerTexture2D_525862af08b541f6a0203012b9129428);
TEXTURE2D(Texture2D_38057d2429cb4a43967f823b65b70d27); SAMPLER(samplerTexture2D_38057d2429cb4a43967f823b65b70d27);
#define P_Texture Texture2D_525862af08b541f6a0203012b9129428
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_525862af08b541f6a0203012b9129428, samplerTexture2D_525862af08b541f6a0203012b9129428, uv)
#define P_ColorTexture Texture2D_38057d2429cb4a43967f823b65b70d27
#define SAMPLE_ColorTexture(uv) SAMPLE_TEXTURE2D(Texture2D_38057d2429cb4a43967f823b65b70d27, samplerTexture2D_38057d2429cb4a43967f823b65b70d27, uv)
#define P_Color Color_fbe4d3412e9b40b98393fcc245dc8a38

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float2 uv = uv0 * 2 + float2(0, 1);
    float4 tex = SAMPLE_Texture(uv);
    s.albedo = lerp(tex.rgb, tex.rgb * P_Color.rgb, SAMPLE_ColorTexture(uv).r);
    s.alpha = tex.a;
    s.smoothness = 0.5;
    clip(s.alpha - 0.5);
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
