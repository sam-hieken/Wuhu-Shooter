Shader "Shader Graphs/FadeTextureWithTwoColors" {
	Properties {
		[NoScaleOffset] Texture2D_2c1ec1132aed434fab2062aa3af23518 ("Texture", 2D) = "white" {}
		[NoScaleOffset] Texture2D_f5727f2467d240b3b6b7d1b40002114c ("BlendTexture", 2D) = "white" {}
		Color_fe50003fb3804b5888886e0691d0f87a ("Color1", Vector) = (0.3764706,0.3764706,0.3764706,1)
		_Color2 ("Color2", Vector) = (0,0,0,0)
		Color_a3c162a2e7274fb5a61d32b8fe796d36 ("Emission", Vector) = (0,0,0,0)
		Vector1_f997413b9504454da626161f63624752 ("TilingX", Float) = 1
		Vector1_b562e7bf39f5471aba74bef43f12f02f ("TilingY", Float) = 1
		Vector1_9f840408c9ad41c38f5089aa2ead5e8e ("Rotation", Float) = 0
		Vector1_66719ddd0a764f00a13fc2efddb368a0 ("Vertigo1", Float) = 0
		Vector1_328419d7d690416eb6890d43cc492476 ("Vertigo2", Float) = 0
		Vector1_bdb35406a25b4500a0bd129b1417ab21 ("Metallic", Float) = 0
		Vector1_982f3e4a8fd3451299b318644d486ccb ("Smoothness", Float) = 0.5
		Vector1_6c102fb549484537bed428e6983bd4a6 ("AmbientOcclusion", Float) = 1
		[ToggleUI] Boolean_13b9844b306e4045b6a92c48944ca463 ("UseRedInstead", Float) = 0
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