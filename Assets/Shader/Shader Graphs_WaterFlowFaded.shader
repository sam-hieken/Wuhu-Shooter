Shader "Shader Graphs/WaterFlowFaded" {
	Properties {
		[NoScaleOffset] Texture2D_5a9864c302ba4bfd8a5112915c9ebb19 ("Texture1", 2D) = "white" {}
		[NoScaleOffset] Texture2D_9080f28d9b3c4836ab1b61af01a0f72c ("Texture2", 2D) = "white" {}
		[NoScaleOffset] Texture2D_3366f3e7939b4284a46b334e625d30b2 ("Fader", 2D) = "white" {}
		Color_1192fd8fd7954784910b675b4766a661 ("Color", Vector) = (1,1,1,1)
		Vector2_94598e2bf7864e3485cada31f3f3bdb0 ("Tiling1", Vector) = (1,1,0,0)
		Vector2_915defa472704459b56c80819ed17446 ("Tiling2", Vector) = (1,1,0,0)
		Vector2_418b9a103e1a4a1aa34540e533818a5a ("FaderTiling", Vector) = (1,1,0,0)
		Vector2_b468b86a4c5542af814c748b6369ba0d ("Offset1", Vector) = (0,0,0,0)
		Vector2_c7969ff8a97b4f6dbbf3ca06a826c3e3 ("Offset2", Vector) = (0,0,0,0)
		Vector2_6c01832b4ad14f3385fb5a26c85f2c45 ("FaderOffset", Vector) = (0,0,0,0)
		Vector1_9cbff9b5ca114dbc86eb42e3fc1e5d47 ("XSpeed1", Float) = 0
		Vector1_0ec5bf49e2c34ae5a72df6bb7071f2dc ("YSpeed1", Float) = 0
		Vector1_2ad865a7d1f646d796d0269a764cd559 ("XSpeed2", Float) = 0
		Vector1_43422925271545f997480c4ce5d348ac ("YSpeed2", Float) = 0
		Vector1_02f0f4cd9f41425cacd55ce9a6b72ea7 ("Alpha1", Range(0, 1)) = 1
		Vector1_52ff48f54e0a49c48c63bc61bec5057e ("Alpha2", Range(0, 1)) = 1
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