// Port of the original game's "WavingFlagDoubleSided" Shader Graph. The math and render state were
// recovered from the compiled shader in the v1.2.1 build.
Shader "Shader Graphs/WavingFlagDoubleSided"
{
    Properties
    {
        Texture2D_a57ff35a5cf64beebab580501e3f60cd ("Texture2D", 2D) = "white" {}
        Color_69052d9963d547c7b217a0382fddfd34 ("Color", Color) = (1,1,1,1)
        Vector4_f83883cb561d421aae40d36dfb92d5c9 ("TilingOffset", Vector) = (1,1,0,0)
        Vector1_6aed42c4acbf462196fda3d76517577f ("WavingSpeed", Float) = 1
        Texture2D_5c9ed7b0097e4dd19bbb59499063016b ("WaveMask", 2D) = "white" {}
        Vector2_bd8fc22158d643448ea2d40e798e16d9 ("WaveScaling", Vector) = (1,1,0,0)
        Vector3_aac0f654fcb24a728abef4457d66c05d ("WavingStrength", Vector) = (0,0,1,0)
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "Queue" = "Geometry" "RenderPipeline" = "UniversalPipeline" }

        Pass
        {
            Name "Universal Forward"
            Tags { "LightMode" = "UniversalForward" }
            Cull Off
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            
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
    float4 Color_69052d9963d547c7b217a0382fddfd34;
    float4 Vector4_f83883cb561d421aae40d36dfb92d5c9;
    float Vector1_6aed42c4acbf462196fda3d76517577f;
    float4 Vector2_bd8fc22158d643448ea2d40e798e16d9;
    float4 Vector3_aac0f654fcb24a728abef4457d66c05d;
CBUFFER_END
TEXTURE2D(Texture2D_a57ff35a5cf64beebab580501e3f60cd); SAMPLER(samplerTexture2D_a57ff35a5cf64beebab580501e3f60cd);
TEXTURE2D(Texture2D_5c9ed7b0097e4dd19bbb59499063016b); SAMPLER(samplerTexture2D_5c9ed7b0097e4dd19bbb59499063016b);
#define P_Texture2D Texture2D_a57ff35a5cf64beebab580501e3f60cd
#define SAMPLE_Texture2D(uv) SAMPLE_TEXTURE2D(Texture2D_a57ff35a5cf64beebab580501e3f60cd, samplerTexture2D_a57ff35a5cf64beebab580501e3f60cd, uv)
#define P_Color Color_69052d9963d547c7b217a0382fddfd34
#define P_TilingOffset Vector4_f83883cb561d421aae40d36dfb92d5c9
#define P_WavingSpeed Vector1_6aed42c4acbf462196fda3d76517577f
#define P_WaveMask Texture2D_5c9ed7b0097e4dd19bbb59499063016b
#define SAMPLE_WaveMask(uv) SAMPLE_TEXTURE2D(Texture2D_5c9ed7b0097e4dd19bbb59499063016b, samplerTexture2D_5c9ed7b0097e4dd19bbb59499063016b, uv)
#define P_WaveScaling Vector2_bd8fc22158d643448ea2d40e798e16d9
#define P_WavingStrength Vector3_aac0f654fcb24a728abef4457d66c05d

float2 NoiseDir(float2 p)
{
    p = p % 289;
    float x = (34 * p.x + 1) * p.x % 289 + p.y;
    x = (34 * x + 1) * x % 289;
    x = frac(x / 41) * 2 - 1;
    return normalize(float2(x - floor(x + 0.5), abs(x) - 0.5));
}
float3 Displace(float3 positionOS, float2 uv0)
{
    float2 p = (uv0 * P_WaveScaling.xy + float2(_TimeParameters.x * P_WavingSpeed, 0)) * 16;
    float2 ip = floor(p), fp = frac(p);
    float d00 = dot(NoiseDir(ip), fp);
    float d01 = dot(NoiseDir(ip + float2(0, 1)), fp - float2(0, 1));
    float d10 = dot(NoiseDir(ip + float2(1, 0)), fp - float2(1, 0));
    float d11 = dot(NoiseDir(ip + float2(1, 1)), fp - float2(1, 1));
    fp = fp * fp * fp * (fp * (fp * 6 - 15) + 10);
    float n = lerp(lerp(d00, d01, fp.y), lerp(d10, d11, fp.y), fp.x) + 0.5;
    float mask = SAMPLE_TEXTURE2D_LOD(P_WaveMask, sampler_LinearRepeat, uv0, 1).r;
    return positionOS * (1 + n * mask * P_WavingStrength.xyz);
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    s.albedo = SAMPLE_Texture2D(uv0 * P_TilingOffset.xy + P_TilingOffset.zw).rgb * P_Color.rgb;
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
            
            #define CLIP_ALPHA(a)
            #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW
            #define SHADOW_PASS
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            float3 _LightDirection;
            float3 _LightPosition;
CBUFFER_START(UnityPerMaterial)
    float4 Color_69052d9963d547c7b217a0382fddfd34;
    float4 Vector4_f83883cb561d421aae40d36dfb92d5c9;
    float Vector1_6aed42c4acbf462196fda3d76517577f;
    float4 Vector2_bd8fc22158d643448ea2d40e798e16d9;
    float4 Vector3_aac0f654fcb24a728abef4457d66c05d;
CBUFFER_END
TEXTURE2D(Texture2D_a57ff35a5cf64beebab580501e3f60cd); SAMPLER(samplerTexture2D_a57ff35a5cf64beebab580501e3f60cd);
TEXTURE2D(Texture2D_5c9ed7b0097e4dd19bbb59499063016b); SAMPLER(samplerTexture2D_5c9ed7b0097e4dd19bbb59499063016b);
#define P_Texture2D Texture2D_a57ff35a5cf64beebab580501e3f60cd
#define SAMPLE_Texture2D(uv) SAMPLE_TEXTURE2D(Texture2D_a57ff35a5cf64beebab580501e3f60cd, samplerTexture2D_a57ff35a5cf64beebab580501e3f60cd, uv)
#define P_Color Color_69052d9963d547c7b217a0382fddfd34
#define P_TilingOffset Vector4_f83883cb561d421aae40d36dfb92d5c9
#define P_WavingSpeed Vector1_6aed42c4acbf462196fda3d76517577f
#define P_WaveMask Texture2D_5c9ed7b0097e4dd19bbb59499063016b
#define SAMPLE_WaveMask(uv) SAMPLE_TEXTURE2D(Texture2D_5c9ed7b0097e4dd19bbb59499063016b, samplerTexture2D_5c9ed7b0097e4dd19bbb59499063016b, uv)
#define P_WaveScaling Vector2_bd8fc22158d643448ea2d40e798e16d9
#define P_WavingStrength Vector3_aac0f654fcb24a728abef4457d66c05d

float2 NoiseDir(float2 p)
{
    p = p % 289;
    float x = (34 * p.x + 1) * p.x % 289 + p.y;
    x = (34 * x + 1) * x % 289;
    x = frac(x / 41) * 2 - 1;
    return normalize(float2(x - floor(x + 0.5), abs(x) - 0.5));
}
float3 Displace(float3 positionOS, float2 uv0)
{
    float2 p = (uv0 * P_WaveScaling.xy + float2(_TimeParameters.x * P_WavingSpeed, 0)) * 16;
    float2 ip = floor(p), fp = frac(p);
    float d00 = dot(NoiseDir(ip), fp);
    float d01 = dot(NoiseDir(ip + float2(0, 1)), fp - float2(0, 1));
    float d10 = dot(NoiseDir(ip + float2(1, 0)), fp - float2(1, 0));
    float d11 = dot(NoiseDir(ip + float2(1, 1)), fp - float2(1, 1));
    fp = fp * fp * fp * (fp * (fp * 6 - 15) + 10);
    float n = lerp(lerp(d00, d01, fp.y), lerp(d10, d11, fp.y), fp.x) + 0.5;
    float mask = SAMPLE_TEXTURE2D_LOD(P_WaveMask, sampler_LinearRepeat, uv0, 1).r;
    return positionOS * (1 + n * mask * P_WavingStrength.xyz);
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    s.albedo = SAMPLE_Texture2D(uv0 * P_TilingOffset.xy + P_TilingOffset.zw).rgb * P_Color.rgb;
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
            
            #define CLIP_ALPHA(a)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Color_69052d9963d547c7b217a0382fddfd34;
    float4 Vector4_f83883cb561d421aae40d36dfb92d5c9;
    float Vector1_6aed42c4acbf462196fda3d76517577f;
    float4 Vector2_bd8fc22158d643448ea2d40e798e16d9;
    float4 Vector3_aac0f654fcb24a728abef4457d66c05d;
CBUFFER_END
TEXTURE2D(Texture2D_a57ff35a5cf64beebab580501e3f60cd); SAMPLER(samplerTexture2D_a57ff35a5cf64beebab580501e3f60cd);
TEXTURE2D(Texture2D_5c9ed7b0097e4dd19bbb59499063016b); SAMPLER(samplerTexture2D_5c9ed7b0097e4dd19bbb59499063016b);
#define P_Texture2D Texture2D_a57ff35a5cf64beebab580501e3f60cd
#define SAMPLE_Texture2D(uv) SAMPLE_TEXTURE2D(Texture2D_a57ff35a5cf64beebab580501e3f60cd, samplerTexture2D_a57ff35a5cf64beebab580501e3f60cd, uv)
#define P_Color Color_69052d9963d547c7b217a0382fddfd34
#define P_TilingOffset Vector4_f83883cb561d421aae40d36dfb92d5c9
#define P_WavingSpeed Vector1_6aed42c4acbf462196fda3d76517577f
#define P_WaveMask Texture2D_5c9ed7b0097e4dd19bbb59499063016b
#define SAMPLE_WaveMask(uv) SAMPLE_TEXTURE2D(Texture2D_5c9ed7b0097e4dd19bbb59499063016b, samplerTexture2D_5c9ed7b0097e4dd19bbb59499063016b, uv)
#define P_WaveScaling Vector2_bd8fc22158d643448ea2d40e798e16d9
#define P_WavingStrength Vector3_aac0f654fcb24a728abef4457d66c05d

float2 NoiseDir(float2 p)
{
    p = p % 289;
    float x = (34 * p.x + 1) * p.x % 289 + p.y;
    x = (34 * x + 1) * x % 289;
    x = frac(x / 41) * 2 - 1;
    return normalize(float2(x - floor(x + 0.5), abs(x) - 0.5));
}
float3 Displace(float3 positionOS, float2 uv0)
{
    float2 p = (uv0 * P_WaveScaling.xy + float2(_TimeParameters.x * P_WavingSpeed, 0)) * 16;
    float2 ip = floor(p), fp = frac(p);
    float d00 = dot(NoiseDir(ip), fp);
    float d01 = dot(NoiseDir(ip + float2(0, 1)), fp - float2(0, 1));
    float d10 = dot(NoiseDir(ip + float2(1, 0)), fp - float2(1, 0));
    float d11 = dot(NoiseDir(ip + float2(1, 1)), fp - float2(1, 1));
    fp = fp * fp * fp * (fp * (fp * 6 - 15) + 10);
    float n = lerp(lerp(d00, d01, fp.y), lerp(d10, d11, fp.y), fp.x) + 0.5;
    float mask = SAMPLE_TEXTURE2D_LOD(P_WaveMask, sampler_LinearRepeat, uv0, 1).r;
    return positionOS * (1 + n * mask * P_WavingStrength.xyz);
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    s.albedo = SAMPLE_Texture2D(uv0 * P_TilingOffset.xy + P_TilingOffset.zw).rgb * P_Color.rgb;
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
            
            #define CLIP_ALPHA(a)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
CBUFFER_START(UnityPerMaterial)
    float4 Color_69052d9963d547c7b217a0382fddfd34;
    float4 Vector4_f83883cb561d421aae40d36dfb92d5c9;
    float Vector1_6aed42c4acbf462196fda3d76517577f;
    float4 Vector2_bd8fc22158d643448ea2d40e798e16d9;
    float4 Vector3_aac0f654fcb24a728abef4457d66c05d;
CBUFFER_END
TEXTURE2D(Texture2D_a57ff35a5cf64beebab580501e3f60cd); SAMPLER(samplerTexture2D_a57ff35a5cf64beebab580501e3f60cd);
TEXTURE2D(Texture2D_5c9ed7b0097e4dd19bbb59499063016b); SAMPLER(samplerTexture2D_5c9ed7b0097e4dd19bbb59499063016b);
#define P_Texture2D Texture2D_a57ff35a5cf64beebab580501e3f60cd
#define SAMPLE_Texture2D(uv) SAMPLE_TEXTURE2D(Texture2D_a57ff35a5cf64beebab580501e3f60cd, samplerTexture2D_a57ff35a5cf64beebab580501e3f60cd, uv)
#define P_Color Color_69052d9963d547c7b217a0382fddfd34
#define P_TilingOffset Vector4_f83883cb561d421aae40d36dfb92d5c9
#define P_WavingSpeed Vector1_6aed42c4acbf462196fda3d76517577f
#define P_WaveMask Texture2D_5c9ed7b0097e4dd19bbb59499063016b
#define SAMPLE_WaveMask(uv) SAMPLE_TEXTURE2D(Texture2D_5c9ed7b0097e4dd19bbb59499063016b, samplerTexture2D_5c9ed7b0097e4dd19bbb59499063016b, uv)
#define P_WaveScaling Vector2_bd8fc22158d643448ea2d40e798e16d9
#define P_WavingStrength Vector3_aac0f654fcb24a728abef4457d66c05d

float2 NoiseDir(float2 p)
{
    p = p % 289;
    float x = (34 * p.x + 1) * p.x % 289 + p.y;
    x = (34 * x + 1) * x % 289;
    x = frac(x / 41) * 2 - 1;
    return normalize(float2(x - floor(x + 0.5), abs(x) - 0.5));
}
float3 Displace(float3 positionOS, float2 uv0)
{
    float2 p = (uv0 * P_WaveScaling.xy + float2(_TimeParameters.x * P_WavingSpeed, 0)) * 16;
    float2 ip = floor(p), fp = frac(p);
    float d00 = dot(NoiseDir(ip), fp);
    float d01 = dot(NoiseDir(ip + float2(0, 1)), fp - float2(0, 1));
    float d10 = dot(NoiseDir(ip + float2(1, 0)), fp - float2(1, 0));
    float d11 = dot(NoiseDir(ip + float2(1, 1)), fp - float2(1, 1));
    fp = fp * fp * fp * (fp * (fp * 6 - 15) + 10);
    float n = lerp(lerp(d00, d01, fp.y), lerp(d10, d11, fp.y), fp.x) + 0.5;
    float mask = SAMPLE_TEXTURE2D_LOD(P_WaveMask, sampler_LinearRepeat, uv0, 1).r;
    return positionOS * (1 + n * mask * P_WavingStrength.xyz);
}

void Surface(float2 uv0, float2 uv1, float3 positionWS, inout SurfaceData s)
{

    s.albedo = SAMPLE_Texture2D(uv0 * P_TilingOffset.xy + P_TilingOffset.zw).rgb * P_Color.rgb;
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
