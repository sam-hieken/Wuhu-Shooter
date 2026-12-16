Shader "Shader Graphs/WaterFoam" {
	Properties {
		[NoScaleOffset] Texture2D_ceedf9617d8b4eebb1f6f502c7819557 ("Texture", 2D) = "white" {}
		[NoScaleOffset] Texture2D_e05e6c5045e941f191dc313e413ec7f4 ("Fader", 2D) = "white" {}
		Color_d3d26d1659234d64bddd015f1be3c5a6 ("Color", Vector) = (1,1,1,1)
		Vector1_e8f991e1eb0b4e1fbe8ae873a59bda3d ("Alpha", Range(0, 1)) = 1
		Vector1_ef3f191656e248f5b6a9339bdb038cc4 ("TilingX", Float) = 1
		Vector1_09d412c513f749a6bf1b1b121c1ad086 ("TilingY", Float) = 1
		Vector1_f3284eb713674ea68a218632ecd380a1 ("SineX", Float) = 1
		Vector1_5bfc8aa9c9e14f2ba59536876e6d825c ("SineY", Float) = 1
		Vector1_6bb3c60ab70d42979fe469acb015bda8 ("SpeedX", Float) = 1
		Vector1_8519ca997e414176a03215cabc9a3b30 ("SpeedY", Float) = 1
		Vector1_f019a7269c8e4e4484b324e12742155d ("OffsetX", Float) = 0
		Vector1_3812d3ac13ec48069f46d5d718cd8d09 ("OffsetY", Float) = 0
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