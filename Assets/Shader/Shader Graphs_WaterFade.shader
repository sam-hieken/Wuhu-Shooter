// Port of the original game's "WaterFade" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/WaterFade"
{
    Properties
    {
        Texture2D_27106a34fd8a43f3b3db57da34ce3114 ("Texture1", 2D) = "white" {}
        Vector4_b7ae25240b564507b34e594fb679cf03 ("TilingOffset1", Vector) = (1,1,0,0)
        Color_25e888d2055a44b3922a4ca968681028 ("Color1", Color) = (1,1,1,1)
        Texture2D_3edd271e5d2948269981fda6dcf7bb4a ("Texture2", 2D) = "white" {}
        Vector4_a42694f8300c44558aa1606f12b9e684 ("TilingSpeed2", Vector) = (1,1,0.1,0.1)
        Texture2D_89af63ef6ac44d33877eb19200509172 ("Texture3", 2D) = "white" {}
        Vector4_1eebd7bb8be34d81ba08eb5fa715d9d6 ("TilingSpeed3", Vector) = (1,1,-0.1,0)
        Texture2D_4438b8020b2049f7b7862b77b4f1b357 ("Texture4", 2D) = "white" {}
        Color_3f23095ca2ea40249ab5f196e94b1cc6 ("Color4", Color) = (1,1,1,1)
        Vector2_0e40c1a572da4b2f8552fe476f8a98cf ("Refract", Vector) = (0,0,0,0)
        Vector1_d60e6266674a41fc8fa2003a54727726 ("Strength", Float) = 1
        Texture2D_8209ce269e2144b3b6b51bcfb3238883 ("Fader", 2D) = "white" {}
        Vector4_75ccfae83ef44f51bb2225199a778f31 ("FaderTilingOffset", Vector) = (1,1,0,0)
        Color_1597ab482c6e4c449da83882629d3156 ("Color1B", Color) = (1,1,1,1)
        Color_4acadd41f6b442dd99a05bc1681d890a ("Color4B", Color) = (1,1,1,1)
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "Queue" = "Geometry" "RenderPipeline" = "UniversalPipeline" }

        Pass
        {
            Name "Universal Forward"
            Cull Off
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Fog.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Vector4_b7ae25240b564507b34e594fb679cf03;
    float4 Color_25e888d2055a44b3922a4ca968681028;
    float4 Vector4_a42694f8300c44558aa1606f12b9e684;
    float4 Vector4_1eebd7bb8be34d81ba08eb5fa715d9d6;
    float4 Color_3f23095ca2ea40249ab5f196e94b1cc6;
    float4 Vector2_0e40c1a572da4b2f8552fe476f8a98cf;
    float Vector1_d60e6266674a41fc8fa2003a54727726;
    float4 Vector4_75ccfae83ef44f51bb2225199a778f31;
    float4 Color_1597ab482c6e4c449da83882629d3156;
    float4 Color_4acadd41f6b442dd99a05bc1681d890a;
CBUFFER_END
TEXTURE2D(Texture2D_27106a34fd8a43f3b3db57da34ce3114); SAMPLER(samplerTexture2D_27106a34fd8a43f3b3db57da34ce3114);
TEXTURE2D(Texture2D_3edd271e5d2948269981fda6dcf7bb4a); SAMPLER(samplerTexture2D_3edd271e5d2948269981fda6dcf7bb4a);
TEXTURE2D(Texture2D_89af63ef6ac44d33877eb19200509172); SAMPLER(samplerTexture2D_89af63ef6ac44d33877eb19200509172);
TEXTURE2D(Texture2D_4438b8020b2049f7b7862b77b4f1b357); SAMPLER(samplerTexture2D_4438b8020b2049f7b7862b77b4f1b357);
TEXTURE2D(Texture2D_8209ce269e2144b3b6b51bcfb3238883); SAMPLER(samplerTexture2D_8209ce269e2144b3b6b51bcfb3238883);
#define P_Texture1 Texture2D_27106a34fd8a43f3b3db57da34ce3114
#define SAMPLE_Texture1(uv) SAMPLE_TEXTURE2D(Texture2D_27106a34fd8a43f3b3db57da34ce3114, samplerTexture2D_27106a34fd8a43f3b3db57da34ce3114, uv)
#define P_TilingOffset1 Vector4_b7ae25240b564507b34e594fb679cf03
#define P_Color1 Color_25e888d2055a44b3922a4ca968681028
#define P_Texture2 Texture2D_3edd271e5d2948269981fda6dcf7bb4a
#define SAMPLE_Texture2(uv) SAMPLE_TEXTURE2D(Texture2D_3edd271e5d2948269981fda6dcf7bb4a, samplerTexture2D_3edd271e5d2948269981fda6dcf7bb4a, uv)
#define P_TilingSpeed2 Vector4_a42694f8300c44558aa1606f12b9e684
#define P_Texture3 Texture2D_89af63ef6ac44d33877eb19200509172
#define SAMPLE_Texture3(uv) SAMPLE_TEXTURE2D(Texture2D_89af63ef6ac44d33877eb19200509172, samplerTexture2D_89af63ef6ac44d33877eb19200509172, uv)
#define P_TilingSpeed3 Vector4_1eebd7bb8be34d81ba08eb5fa715d9d6
#define P_Texture4 Texture2D_4438b8020b2049f7b7862b77b4f1b357
#define SAMPLE_Texture4(uv) SAMPLE_TEXTURE2D(Texture2D_4438b8020b2049f7b7862b77b4f1b357, samplerTexture2D_4438b8020b2049f7b7862b77b4f1b357, uv)
#define P_Color4 Color_3f23095ca2ea40249ab5f196e94b1cc6
#define P_Refract Vector2_0e40c1a572da4b2f8552fe476f8a98cf
#define P_Strength Vector1_d60e6266674a41fc8fa2003a54727726
#define P_Fader Texture2D_8209ce269e2144b3b6b51bcfb3238883
#define SAMPLE_Fader(uv) SAMPLE_TEXTURE2D(Texture2D_8209ce269e2144b3b6b51bcfb3238883, samplerTexture2D_8209ce269e2144b3b6b51bcfb3238883, uv)
#define P_FaderTilingOffset Vector4_75ccfae83ef44f51bb2225199a778f31
#define P_Color1B Color_1597ab482c6e4c449da83882629d3156
#define P_Color4B Color_4acadd41f6b442dd99a05bc1681d890a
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

    float3 a = 1 - SAMPLE_Texture3(uv0 * P_TilingSpeed3.xy + t * P_TilingSpeed3.zw).rgb;
    float3 b = SAMPLE_Texture2(uv0 * P_TilingSpeed2.xy + t * P_TilingSpeed2.zw).rgb;
    float3 waves = lerp(b, 1 - abs(a - b), P_Strength);
    float2 reflUV = lerp(screenUV, waves.xy, P_Refract.xy);
    float3 top = waves * SAMPLE_Texture4(reflUV).rgb * P_Color4.rgb;
    float3 base = SAMPLE_Texture1(uv0 * P_TilingOffset1.xy + P_TilingOffset1.zw).rgb;
    float3 dodged = base / (1 - clamp(waves * base, 0.000001, 0.999999));

    float f = SAMPLE_Fader(uv1 * P_FaderTilingOffset.xy + P_FaderTilingOffset.zw).a;
    top = lerp(top, top * P_Color4B.rgb, f);
    return float4(top + lerp(dodged * P_Color1.rgb, dodged * P_Color1B.rgb, f), 1);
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
            Cull Off
            ColorMask R
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Vector4_b7ae25240b564507b34e594fb679cf03;
    float4 Color_25e888d2055a44b3922a4ca968681028;
    float4 Vector4_a42694f8300c44558aa1606f12b9e684;
    float4 Vector4_1eebd7bb8be34d81ba08eb5fa715d9d6;
    float4 Color_3f23095ca2ea40249ab5f196e94b1cc6;
    float4 Vector2_0e40c1a572da4b2f8552fe476f8a98cf;
    float Vector1_d60e6266674a41fc8fa2003a54727726;
    float4 Vector4_75ccfae83ef44f51bb2225199a778f31;
    float4 Color_1597ab482c6e4c449da83882629d3156;
    float4 Color_4acadd41f6b442dd99a05bc1681d890a;
CBUFFER_END
TEXTURE2D(Texture2D_27106a34fd8a43f3b3db57da34ce3114); SAMPLER(samplerTexture2D_27106a34fd8a43f3b3db57da34ce3114);
TEXTURE2D(Texture2D_3edd271e5d2948269981fda6dcf7bb4a); SAMPLER(samplerTexture2D_3edd271e5d2948269981fda6dcf7bb4a);
TEXTURE2D(Texture2D_89af63ef6ac44d33877eb19200509172); SAMPLER(samplerTexture2D_89af63ef6ac44d33877eb19200509172);
TEXTURE2D(Texture2D_4438b8020b2049f7b7862b77b4f1b357); SAMPLER(samplerTexture2D_4438b8020b2049f7b7862b77b4f1b357);
TEXTURE2D(Texture2D_8209ce269e2144b3b6b51bcfb3238883); SAMPLER(samplerTexture2D_8209ce269e2144b3b6b51bcfb3238883);
float4 vert(float4 p : POSITION) : SV_POSITION { return TransformObjectToHClip(p.xyz); }
half4 frag() : SV_Target { return 0; }
            ENDHLSL
        }
    }
    Fallback "Hidden/Universal Render Pipeline/FallbackError"
}
