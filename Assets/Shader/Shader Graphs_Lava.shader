// Port of the original game's "Lava" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/Lava"
{
    Properties
    {
        Texture2D_44aea2f2fdb74705afd7fc9eb2d2e66f ("Texture1", 2D) = "white" {}
        Vector2_ba70ba1267a249658211d06a2fe2a008 ("Tiling1", Vector) = (1,1,0,0)
        Vector2_af89143c584443df95a1415f3746b3f6 ("Scroll1", Vector) = (0,0,0,0)
        Texture2D_5459f3935ba94b66b29ea4bcbef0f1cc ("Texture2", 2D) = "white" {}
        Vector2_bdb3f18b8aa246869f616dcefed41f7c ("Tiling2", Vector) = (1,1,0,0)
        Vector2_8d866508d4c94b7fa5535e88ac1814bd ("Scroll2", Vector) = (0,0,0,0)
        Texture2D_d71055ad88b74801b5ff3744228b6aa6 ("Texture3", 2D) = "white" {}
        Vector2_0f90ec3361334a94a4641121806dccc5 ("Tiling3", Vector) = (1,1,0,0)
        Vector2_47c6d091a8844c3cbf9c94aa692767e4 ("Scroll3", Vector) = (0,0,0,0)
        Texture2D_b549e115eac6452c863eae1049cafe11 ("Texture4", 2D) = "white" {}
        Vector2_e148953e978c47f4a96a9b2f286c524b ("Tiling4", Vector) = (1,1,0,0)
        Vector2_e437445d40954097a3e80ce87cd70fae ("Scroll4", Vector) = (0,0,0,0)
        Color_d0c99e092b8249d2bee461147b1d3781 ("Color", Color) = (1,1,1,1)
        Color_93670d58263e47b19bcd9b3fc4835381 ("Color1", Color) = (1,1,1,0)
        Color_70280648f63b41f5bbda3184693b5f30 ("Color2", Color) = (1,1,1,0)
        Vector1_6b4b20b11a6549b8ac8b9df932d3a0f4 ("SineSpeed", Float) = 0
        Vector4_0430665392c44756b99ecb3d60bb0449 ("Distortion", Vector) = (0,0,0,0)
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
    float4 Vector2_ba70ba1267a249658211d06a2fe2a008;
    float4 Vector2_af89143c584443df95a1415f3746b3f6;
    float4 Vector2_bdb3f18b8aa246869f616dcefed41f7c;
    float4 Vector2_8d866508d4c94b7fa5535e88ac1814bd;
    float4 Vector2_0f90ec3361334a94a4641121806dccc5;
    float4 Vector2_47c6d091a8844c3cbf9c94aa692767e4;
    float4 Vector2_e148953e978c47f4a96a9b2f286c524b;
    float4 Vector2_e437445d40954097a3e80ce87cd70fae;
    float4 Color_d0c99e092b8249d2bee461147b1d3781;
    float4 Color_93670d58263e47b19bcd9b3fc4835381;
    float4 Color_70280648f63b41f5bbda3184693b5f30;
    float Vector1_6b4b20b11a6549b8ac8b9df932d3a0f4;
    float4 Vector4_0430665392c44756b99ecb3d60bb0449;
CBUFFER_END
TEXTURE2D(Texture2D_44aea2f2fdb74705afd7fc9eb2d2e66f); SAMPLER(samplerTexture2D_44aea2f2fdb74705afd7fc9eb2d2e66f);
TEXTURE2D(Texture2D_5459f3935ba94b66b29ea4bcbef0f1cc); SAMPLER(samplerTexture2D_5459f3935ba94b66b29ea4bcbef0f1cc);
TEXTURE2D(Texture2D_d71055ad88b74801b5ff3744228b6aa6); SAMPLER(samplerTexture2D_d71055ad88b74801b5ff3744228b6aa6);
TEXTURE2D(Texture2D_b549e115eac6452c863eae1049cafe11); SAMPLER(samplerTexture2D_b549e115eac6452c863eae1049cafe11);
#define P_Texture1 Texture2D_44aea2f2fdb74705afd7fc9eb2d2e66f
#define SAMPLE_Texture1(uv) SAMPLE_TEXTURE2D(Texture2D_44aea2f2fdb74705afd7fc9eb2d2e66f, samplerTexture2D_44aea2f2fdb74705afd7fc9eb2d2e66f, uv)
#define P_Tiling1 Vector2_ba70ba1267a249658211d06a2fe2a008
#define P_Scroll1 Vector2_af89143c584443df95a1415f3746b3f6
#define P_Texture2 Texture2D_5459f3935ba94b66b29ea4bcbef0f1cc
#define SAMPLE_Texture2(uv) SAMPLE_TEXTURE2D(Texture2D_5459f3935ba94b66b29ea4bcbef0f1cc, samplerTexture2D_5459f3935ba94b66b29ea4bcbef0f1cc, uv)
#define P_Tiling2 Vector2_bdb3f18b8aa246869f616dcefed41f7c
#define P_Scroll2 Vector2_8d866508d4c94b7fa5535e88ac1814bd
#define P_Texture3 Texture2D_d71055ad88b74801b5ff3744228b6aa6
#define SAMPLE_Texture3(uv) SAMPLE_TEXTURE2D(Texture2D_d71055ad88b74801b5ff3744228b6aa6, samplerTexture2D_d71055ad88b74801b5ff3744228b6aa6, uv)
#define P_Tiling3 Vector2_0f90ec3361334a94a4641121806dccc5
#define P_Scroll3 Vector2_47c6d091a8844c3cbf9c94aa692767e4
#define P_Texture4 Texture2D_b549e115eac6452c863eae1049cafe11
#define SAMPLE_Texture4(uv) SAMPLE_TEXTURE2D(Texture2D_b549e115eac6452c863eae1049cafe11, samplerTexture2D_b549e115eac6452c863eae1049cafe11, uv)
#define P_Tiling4 Vector2_e148953e978c47f4a96a9b2f286c524b
#define P_Scroll4 Vector2_e437445d40954097a3e80ce87cd70fae
#define P_Color Color_d0c99e092b8249d2bee461147b1d3781
#define P_Color1 Color_93670d58263e47b19bcd9b3fc4835381
#define P_Color2 Color_70280648f63b41f5bbda3184693b5f30
#define P_SineSpeed Vector1_6b4b20b11a6549b8ac8b9df932d3a0f4
#define P_Distortion Vector4_0430665392c44756b99ecb3d60bb0449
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

    float2 uv = lerp(uv0, SAMPLE_Texture4(uv0 * P_Tiling4.xy + t * P_Scroll4.xy).xy, P_Distortion.xy);
    float3 c = SAMPLE_Texture1(uv * P_Tiling1.xy + t * P_Scroll1.xy).rgb;
    float4 l2 = SAMPLE_Texture2(uv * P_Tiling2.xy + t * P_Scroll2.xy);
    c = lerp(c, l2.rgb * P_Color.rgb, l2.a);
    float4 l3 = SAMPLE_Texture3(uv * P_Tiling3.xy + t * P_Scroll3.xy);
    c = lerp(c, l3.rgb * P_Color.rgb, l3.a);
    float4 glow = lerp(P_Color1, P_Color2, sin(t * P_SineSpeed));
    return float4(lerp(c, glow.rgb, glow.a), 1);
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
    float4 Vector2_ba70ba1267a249658211d06a2fe2a008;
    float4 Vector2_af89143c584443df95a1415f3746b3f6;
    float4 Vector2_bdb3f18b8aa246869f616dcefed41f7c;
    float4 Vector2_8d866508d4c94b7fa5535e88ac1814bd;
    float4 Vector2_0f90ec3361334a94a4641121806dccc5;
    float4 Vector2_47c6d091a8844c3cbf9c94aa692767e4;
    float4 Vector2_e148953e978c47f4a96a9b2f286c524b;
    float4 Vector2_e437445d40954097a3e80ce87cd70fae;
    float4 Color_d0c99e092b8249d2bee461147b1d3781;
    float4 Color_93670d58263e47b19bcd9b3fc4835381;
    float4 Color_70280648f63b41f5bbda3184693b5f30;
    float Vector1_6b4b20b11a6549b8ac8b9df932d3a0f4;
    float4 Vector4_0430665392c44756b99ecb3d60bb0449;
CBUFFER_END
TEXTURE2D(Texture2D_44aea2f2fdb74705afd7fc9eb2d2e66f); SAMPLER(samplerTexture2D_44aea2f2fdb74705afd7fc9eb2d2e66f);
TEXTURE2D(Texture2D_5459f3935ba94b66b29ea4bcbef0f1cc); SAMPLER(samplerTexture2D_5459f3935ba94b66b29ea4bcbef0f1cc);
TEXTURE2D(Texture2D_d71055ad88b74801b5ff3744228b6aa6); SAMPLER(samplerTexture2D_d71055ad88b74801b5ff3744228b6aa6);
TEXTURE2D(Texture2D_b549e115eac6452c863eae1049cafe11); SAMPLER(samplerTexture2D_b549e115eac6452c863eae1049cafe11);
float4 vert(float4 p : POSITION) : SV_POSITION { return TransformObjectToHClip(p.xyz); }
half4 frag() : SV_Target { return 0; }
            ENDHLSL
        }
    }
    Fallback "Hidden/Universal Render Pipeline/FallbackError"
}
