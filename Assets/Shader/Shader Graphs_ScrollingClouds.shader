Shader "Shader Graphs/ScrollingClouds" {
	Properties {
		[NoScaleOffset] Texture2D_db9f1c5534524046b0a7a534e3026d74 ("Texture", 2D) = "white" {}
		Color_b2c76697601f4ca3aa12efaab91614b1 ("Color", Vector) = (1,1,1,1)
		Vector2_2e634c4885bf4c4da57aed3857f7bd29 ("Tiling", Vector) = (1,1,0,0)
		Vector2_cea58fc7521d4c5695d18c6f0b50d570 ("Offset", Vector) = (0,0,0,0)
		Vector1_f2322e8ef5414b9c8f1a7d112362e8fd ("XSpeed", Float) = 0
		Vector1_dcadf9e30a6c4a3c923a74d8e74b3d20 ("YSpeed", Float) = 0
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