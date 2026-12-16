Shader "Shader Graphs/WaterShore" {
	Properties {
		[NoScaleOffset] Texture2D_010c64666d4844ea94712d1b5ab056b6 ("Texture", 2D) = "white" {}
		[NoScaleOffset] Texture2D_158aeb92406a456ab90f2aa4471e13c1 ("Fader", 2D) = "white" {}
		Color_26928b0a93c84d0dbfbcc26d3fe15bea ("Color", Vector) = (1,1,1,1)
		Vector2_e064e4f69bbb4a1b847de970b8bee126 ("Tiling", Vector) = (1,1,0,0)
		Vector2_824f4d4218d64103894a18153c2df4b7 ("FaderTiling", Vector) = (0,0,0,0)
		Vector2_d3ca6bd88abb4ba7a488d0aec7555da6 ("FaderOffset", Vector) = (0,0,0,0)
		Vector1_9a346416d7a34da490bfbb1a4bdef016 ("XOffset", Float) = 0
		Vector1_aeb7e840c36f4ccb89b1a248ad2cbe60 ("YOffset", Float) = 0
		Vector1_07a5ea1fb53e4a979ca4020a745eb8d5 ("TimeOffset", Float) = 0
		Vector1_96f75b8be3864f069cd0d358e7548e2e ("SineSpeed", Float) = 1
		Vector1_1eef9edd832445d39c13687771f28226 ("SineSize", Float) = 1
		Vector1_33ae06652b34403f9041c50696d78d70 ("Alpha", Range(0, 1)) = 1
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