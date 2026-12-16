// Port of the original game's "UnlitAlt" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/UnlitAlt"
{
    Properties
    {
        Texture2D_b9c13f28c4c549f5b0e1a08f0b6fe968 ("Texture", 2D) = "white" {}
        Color_e7de8f6d48544d2bb68f5b43cdb5d77e ("Color", Color) = (1,1,1,0)
        Vector2_2885b9f1c39c46cb8ec87536a9b5e4d0 ("Tiling", Vector) = (1,1,0,0)
        Vector2_1e441716ef784d0e8a3a33d206d0c430 ("Offset", Vector) = (0,0,0,0)
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "Queue" = "Geometry" "RenderPipeline" = "UniversalPipeline" }

        Pass
        {
            Name "Universal Forward"
            Cull Back
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Fog.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Color_e7de8f6d48544d2bb68f5b43cdb5d77e;
    float4 Vector2_2885b9f1c39c46cb8ec87536a9b5e4d0;
    float4 Vector2_1e441716ef784d0e8a3a33d206d0c430;
CBUFFER_END
TEXTURE2D(Texture2D_b9c13f28c4c549f5b0e1a08f0b6fe968); SAMPLER(samplerTexture2D_b9c13f28c4c549f5b0e1a08f0b6fe968);
#define P_Texture Texture2D_b9c13f28c4c549f5b0e1a08f0b6fe968
#define SAMPLE_Texture(uv) SAMPLE_TEXTURE2D(Texture2D_b9c13f28c4c549f5b0e1a08f0b6fe968, samplerTexture2D_b9c13f28c4c549f5b0e1a08f0b6fe968, uv)
#define P_Color Color_e7de8f6d48544d2bb68f5b43cdb5d77e
#define P_Tiling Vector2_2885b9f1c39c46cb8ec87536a9b5e4d0
#define P_Offset Vector2_1e441716ef784d0e8a3a33d206d0c430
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

    float3 c = SAMPLE_Texture(uv0 * P_Tiling.xy + P_Offset.xy).rgb;
    return float4(c * P_Color.rgb, 1);
}
half4 frag(Varyings i) : SV_Target
{
    float4 c = Color4Out(i.uv0, i.uv1, GetNormalizedScreenSpaceUV(i.positionCS), _TimeParameters.x);
    c.rgb = MixFog(c.rgb, i.fogFactor);
    return c;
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
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Color_e7de8f6d48544d2bb68f5b43cdb5d77e;
    float4 Vector2_2885b9f1c39c46cb8ec87536a9b5e4d0;
    float4 Vector2_1e441716ef784d0e8a3a33d206d0c430;
CBUFFER_END
TEXTURE2D(Texture2D_b9c13f28c4c549f5b0e1a08f0b6fe968); SAMPLER(samplerTexture2D_b9c13f28c4c549f5b0e1a08f0b6fe968);
float4 vert(float4 p : POSITION) : SV_POSITION { return TransformObjectToHClip(p.xyz); }
half4 frag() : SV_Target { return 0; }
            ENDHLSL
        }
    }
    Fallback "Hidden/Universal Render Pipeline/FallbackError"
}
