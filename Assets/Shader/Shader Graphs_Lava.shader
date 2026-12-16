Shader "Shader Graphs/Lava" {
	Properties {
		[NoScaleOffset] Texture2D_44aea2f2fdb74705afd7fc9eb2d2e66f ("Texture1", 2D) = "white" {}
		Vector2_ba70ba1267a249658211d06a2fe2a008 ("Tiling1", Vector) = (1,1,0,0)
		Vector2_af89143c584443df95a1415f3746b3f6 ("Scroll1", Vector) = (0,0,0,0)
		[NoScaleOffset] Texture2D_5459f3935ba94b66b29ea4bcbef0f1cc ("Texture2", 2D) = "white" {}
		Vector2_bdb3f18b8aa246869f616dcefed41f7c ("Tiling2", Vector) = (1,1,0,0)
		Vector2_8d866508d4c94b7fa5535e88ac1814bd ("Scroll2", Vector) = (0,0,0,0)
		[NoScaleOffset] Texture2D_d71055ad88b74801b5ff3744228b6aa6 ("Texture3", 2D) = "white" {}
		Vector2_0f90ec3361334a94a4641121806dccc5 ("Tiling3", Vector) = (1,1,0,0)
		Vector2_47c6d091a8844c3cbf9c94aa692767e4 ("Scroll3", Vector) = (0,0,0,0)
		[NoScaleOffset] Texture2D_b549e115eac6452c863eae1049cafe11 ("Texture4", 2D) = "white" {}
		Vector2_e148953e978c47f4a96a9b2f286c524b ("Tiling4", Vector) = (1,1,0,0)
		Vector2_e437445d40954097a3e80ce87cd70fae ("Scroll4", Vector) = (0,0,0,0)
		Color_d0c99e092b8249d2bee461147b1d3781 ("Color", Vector) = (1,1,1,1)
		Color_93670d58263e47b19bcd9b3fc4835381 ("Color1", Vector) = (1,1,1,0)
		Color_70280648f63b41f5bbda3184693b5f30 ("Color2", Vector) = (1,1,1,0)
		Vector1_6b4b20b11a6549b8ac8b9df932d3a0f4 ("SineSpeed", Float) = 0
		Vector4_0430665392c44756b99ecb3d60bb0449 ("Distortion", Vector) = (0,0,0,0)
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