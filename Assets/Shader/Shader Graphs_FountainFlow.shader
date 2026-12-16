// Port of the original game's "FountainFlow" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/FountainFlow"
{
    Properties
    {
        Texture2D_5a9864c302ba4bfd8a5112915c9ebb19 ("Texture", 2D) = "white" {}
        Texture2D_3366f3e7939b4284a46b334e625d30b2 ("Fader", 2D) = "white" {}
        Color_1192fd8fd7954784910b675b4766a661 ("Color", Color) = (1,1,1,1)
        Vector2_94598e2bf7864e3485cada31f3f3bdb0 ("Tiling", Vector) = (1,1,0,0)
        Vector2_418b9a103e1a4a1aa34540e533818a5a ("FaderTiling", Vector) = (1,1,0,0)
        Vector2_b468b86a4c5542af814c748b6369ba0d ("Offset", Vector) = (0,0,0,0)
        Vector2_6c01832b4ad14f3385fb5a26c85f2c45 ("FaderOffset", Vector) = (0,0,0,0)
        Vector1_9cbff9b5ca114dbc86eb42e3fc1e5d47 ("XSpeed", Float) = 0
        Vector1_2ad865a7d1f646d796d0269a764cd559 ("YSpeed", Float) = 0
        Vector1_02f0f4cd9f41425cacd55ce9a6b72ea7 ("Alpha", Range(0, 1)) = 1
    }
    SubShader
    {
        Tags { "RenderType" = "Transparent" "Queue" = "Transparent" "RenderPipeline" = "UniversalPipeline" }

        Pass
        {
            Name "Universal Forward"
            Cull Off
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
    float4 Color_1192fd8fd7954784910b675b4766a661;
    float4 Vector2_94598e2bf7864e3485cada31f3f3bdb0;
    float4 Vector2_418b9a103e1a4a1aa34540e533818a5a;
    float4 Vector2_b468b86a4c5542af814c748b6369ba0d;
    float4 Vector2_6c01832b4ad14f3385fb5a26c85f2c45;
    float Vector1_9cbff9b5ca114dbc86eb42e3fc1e5d47;
    float Vector1_2ad865a7d1f646d796d0269a764cd559;
    float Vector1_02f0f4cd9f41425cacd55ce9a6b72ea7;
CBUFFER_END
TEXTURE2D(Texture2D_5a9864c302ba4bfd8a5112915c9ebb19); SAMPLER(samplerTexture2D_5a9864c302ba4bfd8a5112915c9ebb19);
TEXTURE2D(Texture2D_3366f3e7939b4284a46b334e625d30b2); SAMPLER(samplerTexture2D_3366f3e7939b4284a46b334e625d30b2);
#define P_Texture Texture2D_5a9864c302ba4bfd8a5112915c9ebb19
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_5a9864c302ba4bfd8a5112915c9ebb19, samplerTexture2D_5a9864c302ba4bfd8a5112915c9ebb19, uv)
#define P_Fader Texture2D_3366f3e7939b4284a46b334e625d30b2
#define SAMPLE_Fader(uv) SAMPLE_TEXTURE2D(Texture2D_3366f3e7939b4284a46b334e625d30b2, samplerTexture2D_3366f3e7939b4284a46b334e625d30b2, uv)
#define P_Color Color_1192fd8fd7954784910b675b4766a661
#define P_Tiling Vector2_94598e2bf7864e3485cada31f3f3bdb0
#define P_FaderTiling Vector2_418b9a103e1a4a1aa34540e533818a5a
#define P_Offset Vector2_b468b86a4c5542af814c748b6369ba0d
#define P_FaderOffset Vector2_6c01832b4ad14f3385fb5a26c85f2c45
#define P_XSpeed Vector1_9cbff9b5ca114dbc86eb42e3fc1e5d47
#define P_YSpeed Vector1_2ad865a7d1f646d796d0269a764cd559
#define P_Alpha Vector1_02f0f4cd9f41425cacd55ce9a6b72ea7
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

    float fade = SAMPLE_Fader(uv0 * P_FaderTiling.xy + P_FaderOffset.xy).a;
    float4 tex = SAMPLE_Texture(uv0 * P_Tiling.xy + P_Offset.xy + t * float2(P_XSpeed, P_YSpeed));
    return float4(tex.rgb * P_Color.rgb, fade * tex.a * P_Alpha);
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
