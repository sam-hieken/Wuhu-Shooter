// Port of the original game's "FadeTextureWithTwoColors" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/FadeTextureWithTwoColors"
{
    Properties
    {
        Texture2D_2c1ec1132aed434fab2062aa3af23518 ("Texture", 2D) = "white" {}
        Texture2D_f5727f2467d240b3b6b7d1b40002114c ("BlendTexture", 2D) = "white" {}
        Color_fe50003fb3804b5888886e0691d0f87a ("Color1", Color) = (0.376471,0.376471,0.376471,1)
        _Color2 ("Color2", Color) = (0,0,0,0)
        Color_a3c162a2e7274fb5a61d32b8fe796d36 ("Emission", Color) = (0,0,0,0)
        Vector1_f997413b9504454da626161f63624752 ("TilingX", Float) = 1
        Vector1_b562e7bf39f5471aba74bef43f12f02f ("TilingY", Float) = 1
        Vector1_9f840408c9ad41c38f5089aa2ead5e8e ("Rotation", Float) = 0
        Vector1_66719ddd0a764f00a13fc2efddb368a0 ("Vertigo1", Float) = 0
        Vector1_328419d7d690416eb6890d43cc492476 ("Vertigo2", Float) = 0
        Vector1_bdb35406a25b4500a0bd129b1417ab21 ("Metallic", Float) = 0
        Vector1_982f3e4a8fd3451299b318644d486ccb ("Smoothness", Float) = 0.5
        Vector1_6c102fb549484537bed428e6983bd4a6 ("AmbientOcclusion", Float) = 1
        [ToggleUI] Boolean_13b9844b306e4045b6a92c48944ca463 ("UseRedInstead", Float) = 0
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
    float4 Color_fe50003fb3804b5888886e0691d0f87a;
    float4 _Color2;
    float4 Color_a3c162a2e7274fb5a61d32b8fe796d36;
    float Vector1_f997413b9504454da626161f63624752;
    float Vector1_b562e7bf39f5471aba74bef43f12f02f;
    float Vector1_9f840408c9ad41c38f5089aa2ead5e8e;
    float Vector1_66719ddd0a764f00a13fc2efddb368a0;
    float Vector1_328419d7d690416eb6890d43cc492476;
    float Vector1_bdb35406a25b4500a0bd129b1417ab21;
    float Vector1_982f3e4a8fd3451299b318644d486ccb;
    float Vector1_6c102fb549484537bed428e6983bd4a6;
    float Boolean_13b9844b306e4045b6a92c48944ca463;
CBUFFER_END
TEXTURE2D(Texture2D_2c1ec1132aed434fab2062aa3af23518); SAMPLER(samplerTexture2D_2c1ec1132aed434fab2062aa3af23518);
TEXTURE2D(Texture2D_f5727f2467d240b3b6b7d1b40002114c); SAMPLER(samplerTexture2D_f5727f2467d240b3b6b7d1b40002114c);
#define P_Texture Texture2D_2c1ec1132aed434fab2062aa3af23518
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_2c1ec1132aed434fab2062aa3af23518, samplerTexture2D_2c1ec1132aed434fab2062aa3af23518, uv)
#define P_BlendTexture Texture2D_f5727f2467d240b3b6b7d1b40002114c
#define SAMPLE_BlendTexture(uv) SAMPLE_TEXTURE2D(Texture2D_f5727f2467d240b3b6b7d1b40002114c, samplerTexture2D_f5727f2467d240b3b6b7d1b40002114c, uv)
#define P_Color1 Color_fe50003fb3804b5888886e0691d0f87a
#define P_Color2 _Color2
#define P_Emission Color_a3c162a2e7274fb5a61d32b8fe796d36
#define P_TilingX Vector1_f997413b9504454da626161f63624752
#define P_TilingY Vector1_b562e7bf39f5471aba74bef43f12f02f
#define P_Rotation Vector1_9f840408c9ad41c38f5089aa2ead5e8e
#define P_Vertigo1 Vector1_66719ddd0a764f00a13fc2efddb368a0
#define P_Vertigo2 Vector1_328419d7d690416eb6890d43cc492476
#define P_Metallic Vector1_bdb35406a25b4500a0bd129b1417ab21
#define P_Smoothness Vector1_982f3e4a8fd3451299b318644d486ccb
#define P_AmbientOcclusion Vector1_6c102fb549484537bed428e6983bd4a6
#define P_UseRedInstead Boolean_13b9844b306e4045b6a92c48944ca463

float3 Displace(float3 positionOS, float2 uv0)
{
    return positionOS;
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    float sn, cs; sincos(P_Rotation, sn, cs);
    float2 p = float2(positionWS.x + positionWS.y * P_Vertigo1, positionWS.z + positionWS.y * P_Vertigo2) * float2(P_TilingX, P_TilingY) - 0.5;
    float3 tex = SAMPLE_Texture(float2(p.x * cs + p.y * sn, p.y * cs - p.x * sn) + 0.5).rgb;
    float4 blend0 = SAMPLE_BlendTexture(uv0);
    s.alpha = saturate(P_UseRedInstead != 0 ? blend0.r : blend0.a);
    s.metallic = saturate(P_Metallic);
    s.smoothness = saturate(P_Smoothness);
    s.occlusion = min(P_AmbientOcclusion, 1);
    s.emission = P_Emission.rgb;
    float3 a = tex * P_Color1.rgb, b = tex * P_Color2.rgb;
    float3 overlay = a <= 0.5 ? 2 * a * b : 1 - 2 * (1 - a) * (1 - b);
    float4 blend1 = SAMPLE_BlendTexture(uv1);
    s.albedo = 2 * lerp(a, overlay, P_UseRedInstead != 0 ? blend1.r : blend1.a);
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
    }
    Fallback "Hidden/Universal Render Pipeline/FallbackError"
}
