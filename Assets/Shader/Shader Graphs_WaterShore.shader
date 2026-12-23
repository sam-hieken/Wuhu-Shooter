// Port of the original game's "WaterShore" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/WaterShore"
{
    Properties
    {
        Texture2D_010c64666d4844ea94712d1b5ab056b6 ("Texture", 2D) = "white" {}
        Texture2D_158aeb92406a456ab90f2aa4471e13c1 ("Fader", 2D) = "white" {}
        Color_26928b0a93c84d0dbfbcc26d3fe15bea ("Color", Color) = (1,1,1,1)
        Vector2_e064e4f69bbb4a1b847de970b8bee126 ("Tiling", Vector) = (1,1,0,0)
        Vector2_824f4d4218d64103894a18153c2df4b7 ("FaderTiling", Vector) = (0,0,0,0)
        Vector2_d3ca6bd88abb4ba7a488d0aec7555da6 ("FaderOffset", Vector) = (0,0,0,0)
        Vector1_9a346416d7a34da490bfbb1a4bdef016 ("XOffset", Float) = 0
        Vector1_aeb7e840c36f4ccb89b1a248ad2cbe60 ("YOffset", Float) = 0
        Vector1_07a5ea1fb53e4a979ca4020a745eb8d5 ("TimeOffset", Float) = 0
        Vector1_96f75b8be3864f069cd0d358e7548e2e ("SineSpeed", Float) = 1
        Vector1_1eef9edd832445d39c13687771f28226 ("SineSize", Float) = 1
        Vector1_33ae06652b34403f9041c50696d78d70 ("Alpha", Range(0, 1)) = 1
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
    float4 Color_26928b0a93c84d0dbfbcc26d3fe15bea;
    float4 Vector2_e064e4f69bbb4a1b847de970b8bee126;
    float4 Vector2_824f4d4218d64103894a18153c2df4b7;
    float4 Vector2_d3ca6bd88abb4ba7a488d0aec7555da6;
    float Vector1_9a346416d7a34da490bfbb1a4bdef016;
    float Vector1_aeb7e840c36f4ccb89b1a248ad2cbe60;
    float Vector1_07a5ea1fb53e4a979ca4020a745eb8d5;
    float Vector1_96f75b8be3864f069cd0d358e7548e2e;
    float Vector1_1eef9edd832445d39c13687771f28226;
    float Vector1_33ae06652b34403f9041c50696d78d70;
CBUFFER_END
TEXTURE2D(Texture2D_010c64666d4844ea94712d1b5ab056b6); SAMPLER(samplerTexture2D_010c64666d4844ea94712d1b5ab056b6);
TEXTURE2D(Texture2D_158aeb92406a456ab90f2aa4471e13c1); SAMPLER(samplerTexture2D_158aeb92406a456ab90f2aa4471e13c1);
#define P_Texture Texture2D_010c64666d4844ea94712d1b5ab056b6
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_010c64666d4844ea94712d1b5ab056b6, samplerTexture2D_010c64666d4844ea94712d1b5ab056b6, uv)
#define P_Fader Texture2D_158aeb92406a456ab90f2aa4471e13c1
#define SAMPLE_Fader(uv) SAMPLE_TEXTURE2D(Texture2D_158aeb92406a456ab90f2aa4471e13c1, samplerTexture2D_158aeb92406a456ab90f2aa4471e13c1, uv)
#define P_Color Color_26928b0a93c84d0dbfbcc26d3fe15bea
#define P_Tiling Vector2_e064e4f69bbb4a1b847de970b8bee126
#define P_FaderTiling Vector2_824f4d4218d64103894a18153c2df4b7
#define P_FaderOffset Vector2_d3ca6bd88abb4ba7a488d0aec7555da6
#define P_XOffset Vector1_9a346416d7a34da490bfbb1a4bdef016
#define P_YOffset Vector1_aeb7e840c36f4ccb89b1a248ad2cbe60
#define P_TimeOffset Vector1_07a5ea1fb53e4a979ca4020a745eb8d5
#define P_SineSpeed Vector1_96f75b8be3864f069cd0d358e7548e2e
#define P_SineSize Vector1_1eef9edd832445d39c13687771f28226
#define P_Alpha Vector1_33ae06652b34403f9041c50696d78d70

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float wash = sin((_TimeParameters.x + P_TimeOffset) * P_SineSpeed) * P_SineSize;
    float4 tex = SAMPLE_Texture(float2(uv0.x * P_Tiling.x + P_XOffset, uv0.y * P_Tiling.y + wash + P_YOffset));
    s.albedo = tex.rgb * P_Color.rgb;
    s.alpha = saturate(SAMPLE_Fader(uv0 * P_FaderTiling.xy + P_FaderOffset.xy).a * tex.a * P_Alpha);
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
    float4 Color_26928b0a93c84d0dbfbcc26d3fe15bea;
    float4 Vector2_e064e4f69bbb4a1b847de970b8bee126;
    float4 Vector2_824f4d4218d64103894a18153c2df4b7;
    float4 Vector2_d3ca6bd88abb4ba7a488d0aec7555da6;
    float Vector1_9a346416d7a34da490bfbb1a4bdef016;
    float Vector1_aeb7e840c36f4ccb89b1a248ad2cbe60;
    float Vector1_07a5ea1fb53e4a979ca4020a745eb8d5;
    float Vector1_96f75b8be3864f069cd0d358e7548e2e;
    float Vector1_1eef9edd832445d39c13687771f28226;
    float Vector1_33ae06652b34403f9041c50696d78d70;
CBUFFER_END
TEXTURE2D(Texture2D_010c64666d4844ea94712d1b5ab056b6); SAMPLER(samplerTexture2D_010c64666d4844ea94712d1b5ab056b6);
TEXTURE2D(Texture2D_158aeb92406a456ab90f2aa4471e13c1); SAMPLER(samplerTexture2D_158aeb92406a456ab90f2aa4471e13c1);
#define P_Texture Texture2D_010c64666d4844ea94712d1b5ab056b6
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_010c64666d4844ea94712d1b5ab056b6, samplerTexture2D_010c64666d4844ea94712d1b5ab056b6, uv)
#define P_Fader Texture2D_158aeb92406a456ab90f2aa4471e13c1
#define SAMPLE_Fader(uv) SAMPLE_TEXTURE2D(Texture2D_158aeb92406a456ab90f2aa4471e13c1, samplerTexture2D_158aeb92406a456ab90f2aa4471e13c1, uv)
#define P_Color Color_26928b0a93c84d0dbfbcc26d3fe15bea
#define P_Tiling Vector2_e064e4f69bbb4a1b847de970b8bee126
#define P_FaderTiling Vector2_824f4d4218d64103894a18153c2df4b7
#define P_FaderOffset Vector2_d3ca6bd88abb4ba7a488d0aec7555da6
#define P_XOffset Vector1_9a346416d7a34da490bfbb1a4bdef016
#define P_YOffset Vector1_aeb7e840c36f4ccb89b1a248ad2cbe60
#define P_TimeOffset Vector1_07a5ea1fb53e4a979ca4020a745eb8d5
#define P_SineSpeed Vector1_96f75b8be3864f069cd0d358e7548e2e
#define P_SineSize Vector1_1eef9edd832445d39c13687771f28226
#define P_Alpha Vector1_33ae06652b34403f9041c50696d78d70

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float wash = sin((_TimeParameters.x + P_TimeOffset) * P_SineSpeed) * P_SineSize;
    float4 tex = SAMPLE_Texture(float2(uv0.x * P_Tiling.x + P_XOffset, uv0.y * P_Tiling.y + wash + P_YOffset));
    s.albedo = tex.rgb * P_Color.rgb;
    s.alpha = saturate(SAMPLE_Fader(uv0 * P_FaderTiling.xy + P_FaderOffset.xy).a * tex.a * P_Alpha);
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
