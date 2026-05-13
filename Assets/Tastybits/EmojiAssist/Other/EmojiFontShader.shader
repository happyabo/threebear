// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'

Shader "UI/Emoji Font" {
	Properties {
		_MainTex ("Font Texture", 2D) = "white" {}
		_EmojiTex ("Emoji Texture", 2D) = "white" {}

		_Color ("Text Color", Color) = (1,1,1,1)
		
		_StencilComp ("Stencil Comparison", Float) = 8
		_Stencil ("Stencil ID", Float) = 0
		_StencilOp ("Stencil Operation", Float) = 0
		_StencilWriteMask ("Stencil Write Mask", Float) = 255
		_StencilReadMask ("Stencil Read Mask", Float) = 255

		_ColorMask ("Color Mask", Float) = 15
	}

	SubShader {

		Tags 
		{
			"Queue"="Transparent"
			"IgnoreProjector"="True"
			"RenderType"="Transparent"
			"PreviewType"="Plane"
		}
		
		Stencil
		{
			Ref [_Stencil]
			Comp [_StencilComp]
			Pass [_StencilOp] 
			ReadMask [_StencilReadMask]
			WriteMask [_StencilWriteMask]
		}
		
		Lighting Off 
		Cull Off 
		ZTest Always
		ZWrite Off 
		Blend SrcAlpha OneMinusSrcAlpha
		ColorMask [_ColorMask]

		Pass 
		{
			CGPROGRAM
			#pragma vertex vert
			#pragma fragment frag

			#include "UnityCG.cginc"

			struct appdata_t {
				float4 vertex : POSITION;
				fixed4 color : COLOR;
				float2 uv_MainTex : TEXCOORD0;
				float2 uv2_EmojiTex : TEXCOORD1;
			};

			struct v2f {
				float4 vertex : SV_POSITION;
				fixed4 color : COLOR;
				float2 uv_MainTex : TEXCOORD0;
 	 			float2 uv2_EmojiTex : TEXCOORD1;
			};

			sampler2D _MainTex;
			sampler2D _EmojiTex;
			uniform float4 _MainTex_ST;
			uniform float4 _EmojiTex_ST;

			uniform fixed4 _Color;
			
			v2f vert (appdata_t v)
			{
				v2f o;
				o.vertex = UnityObjectToClipPos(v.vertex);
				o.color = v.color * _Color;
				o.uv_MainTex = TRANSFORM_TEX(v.uv_MainTex, _MainTex);
				o.uv2_EmojiTex = TRANSFORM_TEX(v.uv2_EmojiTex, _EmojiTex);
#ifdef UNITY_HALF_TEXEL_OFFSET
				o.vertex.xy += (_ScreenParams.zw-1.0)*float2(-1,1);
#endif
				return o;
			}

			fixed4 frag (v2f i) : SV_Target
			{
				fixed4 col = i.color;
				col.a *= tex2D(_MainTex, i.uv_MainTex).a; 

				if( i.uv2_EmojiTex.x == 0 && i.uv2_EmojiTex.y == 0 ) {
					clip (col.a - 0.01);
					return col;
				}

				float4 col_emoji = tex2D (_EmojiTex, i.uv2_EmojiTex ).rgba;
				if( col_emoji.a < 1 ) {
					col_emoji.rgb += (1.0 - col_emoji.a)/2.0;
				}
				return col_emoji;
			}
			ENDCG 
		}
	}
}