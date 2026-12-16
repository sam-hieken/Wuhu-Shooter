Shader "Shader Graphs/WaterOne" {
	Properties {
		[NoScaleOffset] Texture2D_27106a34fd8a43f3b3db57da34ce3114 ("Texture1", 2D) = "white" {}
		Vector4_b7ae25240b564507b34e594fb679cf03 ("TilingOffset1", Vector) = (1,1,0,0)
		Color_25e888d2055a44b3922a4ca968681028 ("Color1", Vector) = (1,1,1,1)
		[NoScaleOffset] Texture2D_3edd271e5d2948269981fda6dcf7bb4a ("Texture2", 2D) = "white" {}
		Vector4_a42694f8300c44558aa1606f12b9e684 ("TilingSpeed2", Vector) = (1,1,0.1,0.1)
		[NoScaleOffset] Texture2D_89af63ef6ac44d33877eb19200509172 ("Texture3", 2D) = "white" {}
		Vector4_1eebd7bb8be34d81ba08eb5fa715d9d6 ("TilingSpeed3", Vector) = (1,1,-0.1,0)
		[NoScaleOffset] Texture2D_4438b8020b2049f7b7862b77b4f1b357 ("Texture4", 2D) = "white" {}
		Color_3f23095ca2ea40249ab5f196e94b1cc6 ("Color4", Vector) = (1,1,1,1)
		Vector2_0e40c1a572da4b2f8552fe476f8a98cf ("Refract", Vector) = (0,0,0,0)
		Vector1_d60e6266674a41fc8fa2003a54727726 ("Strength", Float) = 1
		[HideInInspector] _QueueOffset ("_QueueOffset", Float) = 0
		[HideInInspector] _QueueControl ("_QueueControl", Float) = -1
		[HideInInspector] [NoScaleOffset] unity_Lightmaps ("unity_Lightmaps", 2DArray) = "" {}
		[HideInInspector] [NoScaleOffset] unity_LightmapsInd ("unity_LightmapsInd", 2DArray) = "" {}
		[HideInInspector] [NoScaleOffset] unity_ShadowMasks ("unity_ShadowMasks", 2DArray) = "" {}
	}
	//DummyShaderTextExporter
	SubShader{
		Tags { "RenderType" = "Opaque" }
		LOD 200

		Pass
		{
			HLSLPROGRAM
			#pragma vertex vert
			#pragma fragment frag

			float4x4 unity_ObjectToWorld;
			float4x4 unity_MatrixVP;

			struct Vertex_Stage_Input
			{
				float4 pos : POSITION;
			};

			struct Vertex_Stage_Output
			{
				float4 pos : SV_POSITION;
			};

			Vertex_Stage_Output vert(Vertex_Stage_Input input)
			{
				Vertex_Stage_Output output;
				output.pos = mul(unity_MatrixVP, mul(unity_ObjectToWorld, input.pos));
				return output;
			}

			float4 frag(Vertex_Stage_Output input) : SV_TARGET
			{
				return float4(1.0, 1.0, 1.0, 1.0); // RGBA
			}

			ENDHLSL
		}
	}
	Fallback "Hidden/Shader Graph/FallbackError"
	//CustomEditor "UnityEditor.ShaderGraph.GenericShaderGraphMaterialGUI"
}