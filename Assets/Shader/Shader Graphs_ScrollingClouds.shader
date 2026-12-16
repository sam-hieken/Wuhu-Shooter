// Port of the original game's "ScrollingClouds" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/ScrollingClouds"
{
    Properties
    {
        Texture2D_db9f1c5534524046b0a7a534e3026d74 ("Texture", 2D) = "white" {}
        Color_b2c76697601f4ca3aa12efaab91614b1 ("Color", Color) = (1,1,1,1)
        Vector2_2e634c4885bf4c4da57aed3857f7bd29 ("Tiling", Vector) = (1,1,0,0)
        Vector2_cea58fc7521d4c5695d18c6f0b50d570 ("Offset", Vector) = (0,0,0,0)
        Vector1_f2322e8ef5414b9c8f1a7d112362e8fd ("XSpeed", Float) = 0
        Vector1_dcadf9e30a6c4a3c923a74d8e74b3d20 ("YSpeed", Float) = 0
    }
    SubShader
    {
        Tags { "RenderType" = "Transparent" "Queue" = "Transparent" "RenderPipeline" = "UniversalPipeline" }

        Pass
        {
            Name "Universal Forward"
            Cull Back
            Blend SrcAlpha OneMinusSrcAlpha, One OneMinusSrcAlpha
            ZWrite Off
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Fog.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Color_b2c76697601f4ca3aa12efaab91614b1;
    float4 Vector2_2e634c4885bf4c4da57aed3857f7bd29;
    float4 Vector2_cea58fc7521d4c5695d18c6f0b50d570;
    float Vector1_f2322e8ef5414b9c8f1a7d112362e8fd;
    float Vector1_dcadf9e30a6c4a3c923a74d8e74b3d20;
CBUFFER_END
TEXTURE2D(Texture2D_db9f1c5534524046b0a7a534e3026d74); SAMPLER(samplerTexture2D_db9f1c5534524046b0a7a534e3026d74);
#define P_Texture Texture2D_db9f1c5534524046b0a7a534e3026d74
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_db9f1c5534524046b0a7a534e3026d74, samplerTexture2D_db9f1c5534524046b0a7a534e3026d74, uv)
#define P_Color Color_b2c76697601f4ca3aa12efaab91614b1
#define P_Tiling Vector2_2e634c4885bf4c4da57aed3857f7bd29
#define P_Offset Vector2_cea58fc7521d4c5695d18c6f0b50d570
#define P_XSpeed Vector1_f2322e8ef5414b9c8f1a7d112362e8fd
#define P_YSpeed Vector1_dcadf9e30a6c4a3c923a74d8e74b3d20
struct Attributes
{
    float4 positionOS : POSITION;
    float2 uv0        : TEXCOORD0;
    float2 uv1        : TEXCOORD1;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};
struct Varyings
{
    float4 positionCS : SV_POSITION;
    float2 uv0        : TEXCOORD0;
    float2 uv1        : TEXCOORD1;
    float  fogFactor  : TEXCOORD2;
    UNITY_VERTEX_OUTPUT_STEREO
};
Varyings vert(Attributes v)
{
    Varyings o = (Varyings)0;
    UNITY_SETUP_INSTANCE_ID(v);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    o.positionCS = TransformObjectToHClip(v.positionOS.xyz);
    o.uv0 = v.uv0;
    o.uv1 = v.uv1;
    o.fogFactor = ComputeFogFactor(o.positionCS.z);
    return o;
}
float4 Color4Out(float2 uv0, float2 uv1, float2 screenUV, float t)
{

    float2 uv = uv0 * P_Tiling.xy + P_Offset.xy + t * float2(P_XSpeed, P_YSpeed);
    return SAMPLE_Texture(uv) * P_Color;
}
half4 frag(Varyings i) : SV_Target
{
    float4 c = Color4Out(i.uv0, i.uv1, GetNormalizedScreenSpaceUV(i.positionCS), _TimeParameters.x);
    c.rgb = MixFog(c.rgb, i.fogFactor);
    return c;
}
            ENDHLSL
        }
    }
    Fallback "Hidden/Universal Render Pipeline/FallbackError"
}
