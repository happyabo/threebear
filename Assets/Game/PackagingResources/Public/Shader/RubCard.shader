Shader "Plane/RubCard"
{
	Properties
	{
		_MainTex ("Texture", 2D) = "white" {}		
		_SecTex ("SecTex", 2D) = "white" {}		
		_Radius("Radius",float) = 0
		_PosXMax("PosXMax",float) = 0
		_PosZMax("PosZMax",float) = 0
		_PosHeight("PosHeight",float) = 0
		_PosX("PosX",Range(0,3)) = 0
		_Pos_X("Pos_X",Range(0,3)) = 0
		_PosZ("PosZ",Range(0,3)) = 0
		_Pos_Z("Pos_Z",Range(0,3)) = 0
		_Lerp("Lerp",Range(0,1))=0
	}
	SubShader
	{
		Tags { "Queue"="Transparent" }

		Pass
		{
			Blend SrcAlpha OneMinusSrcAlpha
			Cull Back
			CGPROGRAM
			#pragma vertex vert
			#pragma fragment frag
			
			#include "UnityCG.cginc"

			struct appdata
			{
				float4 vertex : POSITION;
				float2 uv : TEXCOORD0;
			};

			struct v2f
			{
				float2 uv : TEXCOORD0;
				float4 vertex : SV_POSITION;
			};

			sampler2D _MainTex;
			float4 _MainTex_ST;
			float _PosX,_Radius,_PosZ,_Pos_Z,_Pos_X,_Lerp,_PosXMax,_PosZMax,_PosHeight;
			
			float4 GetVertexZ(float4 vertex,float progress)
			{
				float z = vertex.z;
				float perimeter = 2.0 * UNITY_PI * _Radius;
				float lengthLimit = perimeter / 2.0;

				if(progress > 0 && progress <= lengthLimit && z<=lengthLimit)
				{
					float temp =  progress/lengthLimit;
					float radian =(lengthLimit - z) / _Radius;
					float3 pos = float3(vertex.x,(_Radius - cos(radian) * _Radius),(lengthLimit - sin(radian) * _Radius));
					vertex.xyz = lerp(vertex.xyz,pos,temp);
				}
				else if(progress > lengthLimit&& (z > (progress - lengthLimit)&& z <= progress))
				{
					float radian =(lengthLimit - (z - (progress - lengthLimit))) / _Radius;

					vertex.z = (progress - sin(radian) * _Radius);
					vertex.y = (_Radius - cos(radian) * _Radius);
				}
				else if(progress > lengthLimit && z < (progress - lengthLimit))
				{
					float3 center = float3(vertex.x,_Radius,progress);
					float distanceF = distance(center,vertex.xyz);
					float3 dir = normalize(center - vertex.xyz);
					vertex.xyz = vertex.xyz + dir*distanceF * 2;
					vertex.z -=  abs(lengthLimit);
				}
				return vertex;
			}

			float4 GetVertex_Z(float4 vertex,float progress)
			{
				float z = _PosZMax - vertex.z;
				float perimeter = 2.0 * UNITY_PI * _Radius;
				float lengthLimit = perimeter / 2.0;

				if(progress > 0 && progress <= lengthLimit && z<=lengthLimit)
				{
					float temp =  progress/lengthLimit;
					float radian =(lengthLimit - z) / _Radius;
					float3 pos = float3(vertex.x,(_Radius - cos(radian) * _Radius),_PosZMax - (lengthLimit - sin(radian) * _Radius));
					vertex.xyz = lerp(vertex.xyz,pos,temp);
				}
				else if(progress > lengthLimit&& (z > (progress - lengthLimit)&& z <= progress))
				{
					float radian =(lengthLimit - (z - (progress - lengthLimit))) / _Radius;

					vertex.z = _PosZMax - (progress - sin(radian) * _Radius);
					vertex.y = (_Radius - cos(radian) * _Radius);
				}
				else if(progress > lengthLimit && z < (progress - lengthLimit))
				{
					float3 center = float3(vertex.x,_Radius,_PosZMax - progress);
					float distanceF = distance(center,vertex.xyz);
					float3 dir = normalize(center - vertex.xyz);
					vertex.xyz = vertex.xyz + dir*distanceF * 2;
					vertex.z +=  abs(lengthLimit);
				}
				return vertex;
			}

			float4 GetVertexX(float4 vertex,float progress)
			{
				float x = vertex.x;
				float perimeter = 2.0 * UNITY_PI * _Radius;
				float lengthLimit = perimeter / 2.0;

				if(progress > 0 && progress <= lengthLimit)
				{
					if(x <= lengthLimit)
					{
						float temp =  progress/lengthLimit;
						float radian =(lengthLimit - x) / _Radius;
						float3 pos = float3((lengthLimit - sin(radian) * _Radius),(_Radius - cos(radian) * _Radius),vertex.z);
						vertex.xyz = lerp(vertex.xyz,pos,temp);
					}
				}
				else if(progress > lengthLimit && (x > (progress - lengthLimit)&& x <= progress))
				{
					float radian =(lengthLimit - (x - (progress - lengthLimit))) / _Radius;

					vertex.x = (progress - sin(radian) * _Radius);
					vertex.y = (_Radius - cos(radian) * _Radius);
				}
				else if(progress > lengthLimit&&x < (progress - lengthLimit))
				{
					float3 center = float3(progress,_Radius,vertex.z);
					float distanceF = distance(center,vertex.xyz);
					float3 dir = normalize(center - vertex.xyz);
					vertex.xyz = vertex.xyz + dir*distanceF * 2;
					vertex.x -=  abs(lengthLimit);
				}
				
	
				return vertex;
			}

			float4 GetVertex_X(float4 vertex,float progress)
			{
				float x = _PosXMax - vertex.x;
				float perimeter = 2.0 * UNITY_PI * _Radius;
				float lengthLimit = perimeter / 2.0;

				if(progress > 0&&progress <= lengthLimit&&x<=lengthLimit)
				{
					float temp =  progress/lengthLimit;
					float radian =(lengthLimit - x) / _Radius;
					float3 pos = float3(_PosXMax - (lengthLimit - sin(radian) * _Radius),(_Radius - cos(radian) * _Radius),vertex.z);
					vertex.xyz = lerp(vertex.xyz,pos,temp);
				}
				else if(progress > lengthLimit&& (x > (progress - lengthLimit)&& x <= progress))
				{
					float radian =(lengthLimit - (x - (progress - lengthLimit))) / _Radius;

					vertex.x = _PosXMax -(progress - sin(radian) * _Radius);
					vertex.y = (_Radius - cos(radian) * _Radius);
				}
				else if(progress > lengthLimit && x < (progress - lengthLimit))
				{									
					float3 center = float3(_PosXMax - progress,_Radius,vertex.z);
					float distanceF = distance(center,vertex.xyz);
					float3 dir = normalize(center - vertex.xyz);
					vertex.xyz = vertex.xyz + dir*distanceF * 2;
					vertex.x +=  abs(lengthLimit);
				}
				return vertex;
			}

			float4 Rotate(float4 vertex ,float3 axis,float angle)
			{
				vertex.xyz -= axis;
				float s;
				float c;
				sincos(radians(angle),s,c);
				float4x4 rotate = {
				1,0,0,0,
				0,c,-s,0,
				0,s,c,0,
				0,0,0,1
				};
				vertex = mul(rotate,vertex);
				vertex.xyz += axis;
				return vertex;
			}

			v2f vert (appdata v)
			{

				if(_PosZ > 0)
				{
					v.vertex = GetVertexZ(v.vertex,_PosZ);
				}
				else if(_Pos_Z > 0)
				{
					v.vertex = GetVertex_Z(v.vertex,_Pos_Z);
				}
				else if(_PosX > 0)
				{
					v.vertex = GetVertexX(v.vertex,_PosX);
				}
				else if(_Pos_X > 0)
				{
					v.vertex = GetVertex_X(v.vertex,_Pos_X);			
				}
				else if(_Lerp > 0)
				{
					float4 init = Rotate(v.vertex,float3(0,0,_PosZMax/2),180);
					
					float4 temp = GetVertexZ(v.vertex,_PosZMax/2 + _Radius * 1.5);
					temp.y += _PosHeight;
					if(_Lerp <= 0.5)
					{
						temp = Rotate(temp,float3(0,_Radius + _PosHeight,_PosZMax/2),90 * _Lerp*2);
						v.vertex = temp;
					}
					else
					{
						temp = Rotate(temp,float3(0,_Radius + _PosHeight,_PosZMax/2),90);
						v.vertex = lerp(temp,init,(_Lerp - 0.5)*2);
					}
				}

				v2f o;
				o.vertex = UnityObjectToClipPos(v.vertex);
				float s;
				float c;
				sincos(radians(90),s,c);
				float2x2 rotate = {
				c,-s,
				s,c,
				};
				o.uv = mul(v.uv,rotate);
				return o;
			}
			
			fixed4 frag (v2f i) : SV_Target
			{
				fixed4 col = tex2D(_MainTex, i.uv);
				return col;
			}
			ENDCG
		}

		Pass
		{
			Blend SrcAlpha OneMinusSrcAlpha
			Cull Front
			CGPROGRAM
			#pragma vertex vert
			#pragma fragment frag
			
			#include "UnityCG.cginc"

			struct appdata
			{
				float4 vertex : POSITION;
				float2 uv : TEXCOORD0;
			};

			struct v2f
			{
				float2 uv : TEXCOORD0;
				float4 vertex : SV_POSITION;
			};

			sampler2D _SecTex;
			float4 _SecTex_ST;
			float _PosX,_Radius,_PosZ,_Pos_Z,_Pos_X,_Lerp,_PosXMax,_PosZMax,_PosHeight;
			
			float4 GetVertexZ(float4 vertex,float progress)
			{
				float z = vertex.z;
				float perimeter = 2.0 * UNITY_PI * _Radius;
				float lengthLimit = perimeter / 2.0;

				if(progress > 0&&progress <= lengthLimit && z<=lengthLimit)
				{
					float temp =  progress/lengthLimit;
					float radian =(lengthLimit - z) / _Radius;
					float3 pos = float3(vertex.x,(_Radius - cos(radian) * _Radius),(lengthLimit - sin(radian) * _Radius));
					vertex.xyz = lerp(vertex.xyz,pos,temp);
				}
				else if(progress > lengthLimit&& (z > (progress - lengthLimit)&& z <= progress))
				{
					float radian =(lengthLimit - (z - (progress - lengthLimit))) / _Radius;

					vertex.z = (progress - sin(radian) * _Radius);
					vertex.y = (_Radius - cos(radian) * _Radius);
				}
				else if(progress > lengthLimit && z < (progress - lengthLimit))
				{
					float3 center = float3(vertex.x,_Radius,progress);
					float distanceF = distance(center,vertex.xyz);
					float3 dir = normalize(center - vertex.xyz);
					vertex.xyz = vertex.xyz + dir*distanceF * 2;
					vertex.z -=  abs(lengthLimit);
				}
				return vertex;
			}

			float4 GetVertex_Z(float4 vertex,float progress)
			{
				float z =_PosZMax - vertex.z;
				float perimeter = 2.0 * UNITY_PI * _Radius;
				float lengthLimit = perimeter / 2.0;

				if(progress > 0 && progress <= lengthLimit && z<=lengthLimit)
				{
					float temp =  progress/lengthLimit;
					float radian =(lengthLimit - z) / _Radius;
					float3 pos = float3(vertex.x,(_Radius - cos(radian) * _Radius),_PosZMax - (lengthLimit - sin(radian) * _Radius));
					vertex.xyz = lerp(vertex.xyz,pos,temp);
				}
				else if(progress > lengthLimit&& (z > (progress - lengthLimit)&& z <= progress))
				{
					float radian =(lengthLimit - (z - (progress - lengthLimit))) / _Radius;

					vertex.z = _PosZMax - (progress - sin(radian) * _Radius);
					vertex.y = (_Radius - cos(radian) * _Radius);
				}
				else if(progress > lengthLimit && z < (progress - lengthLimit))
				{
					float3 center = float3(vertex.x,_Radius,_PosZMax - progress);
					float distanceF = distance(center,vertex.xyz);
					float3 dir = normalize(center - vertex.xyz);
					vertex.xyz = vertex.xyz + dir*distanceF * 2;
					vertex.z +=  abs(lengthLimit);
				}
				return vertex;
			}

			float4 GetVertexX(float4 vertex,float progress)
			{
				float x = vertex.x;
				float perimeter = 2.0 * UNITY_PI * _Radius;
				float lengthLimit = perimeter / 2.0;

				if(progress > 0 && progress <= lengthLimit)
				{
					if(x <= lengthLimit)
					{
						float temp =  progress/lengthLimit;
						float radian =(lengthLimit - x) / _Radius;
						float3 pos = float3((lengthLimit - sin(radian) * _Radius),(_Radius - cos(radian) * _Radius),vertex.z);
						vertex.xyz = lerp(vertex.xyz,pos,temp);
					}
				}
				else if(progress > lengthLimit && (x > (progress - lengthLimit)&& x <= progress))
				{
					float radian =(lengthLimit - (x - (progress - lengthLimit))) / _Radius;

					vertex.x = (progress - sin(radian) * _Radius);
					vertex.y = (_Radius - cos(radian) * _Radius);
				}
				else if(progress > lengthLimit&&x < (progress - lengthLimit))
				{
					float3 center = float3(progress,_Radius,vertex.z);
					float distanceF = distance(center,vertex.xyz);
					float3 dir = normalize(center - vertex.xyz);
					vertex.xyz = vertex.xyz + dir*distanceF * 2;
					vertex.x -=  abs(lengthLimit);
				}
				
	
				return vertex;
			}

			float4 GetVertex_X(float4 vertex,float progress)
			{
				float x = _PosXMax - vertex.x;
				float perimeter = 2.0 * UNITY_PI * _Radius;
				float lengthLimit = perimeter / 2.0;

				if(progress > 0&&progress <= lengthLimit&&x<=lengthLimit)
				{
					float temp =  progress/lengthLimit;
					float radian =(lengthLimit - x) / _Radius;
					float3 pos = float3(_PosXMax - (lengthLimit - sin(radian) * _Radius),(_Radius - cos(radian) * _Radius),vertex.z);
					vertex.xyz = lerp(vertex.xyz,pos,temp);
				}
				else if(progress > lengthLimit&& (x > (progress - lengthLimit)&& x <= progress))
				{
					float radian =(lengthLimit - (x - (progress - lengthLimit))) / _Radius;

					vertex.x = _PosXMax -(progress - sin(radian) * _Radius);
					vertex.y = (_Radius - cos(radian) * _Radius);
				}
				else if(progress > lengthLimit && x < (progress - lengthLimit))
				{									
					float3 center = float3(_PosXMax - progress,_Radius,vertex.z);
					float distanceF = distance(center,vertex.xyz);
					float3 dir = normalize(center - vertex.xyz);
					vertex.xyz = vertex.xyz + dir*distanceF * 2;
					vertex.x +=  abs(lengthLimit);
				}
				return vertex;
			}

			float4 Rotate(float4 vertex ,float3 axis,float angle)
			{
				vertex.xyz -= axis;
				float s;
				float c;
				sincos(radians(angle),s,c);
				float4x4 rotate = {
				1,0,0,0,
				0,c,-s,0,
				0,s,c,0,
				0,0,0,1
				};
				vertex = mul(rotate,vertex);
				vertex.xyz += axis;
				return vertex;
			}

			v2f vert (appdata v)
			{

				if(_PosZ > 0)
				{
					v.vertex = GetVertexZ(v.vertex,_PosZ);
				}
				else if(_Pos_Z > 0)
				{
					v.vertex = GetVertex_Z(v.vertex,_Pos_Z);
				}
				else if(_PosX > 0)
				{
					v.vertex = GetVertexX(v.vertex,_PosX);
				}
				else if(_Pos_X > 0)
				{
					v.vertex = GetVertex_X(v.vertex,_Pos_X);			
				}
				else if(_Lerp > 0)
				{
					float4 init = Rotate(v.vertex,float3(0,0,_PosZMax/2),180);
					
					float4 temp = GetVertexZ(v.vertex,_PosZMax/2 + _Radius * 1.5);
					temp.y += _PosHeight;
					if(_Lerp <= 0.5)
					{
						temp = Rotate(temp,float3(0,_Radius + _PosHeight,_PosZMax/2),90 * _Lerp*2);
						v.vertex = temp;
					}
					else
					{
						temp = Rotate(temp,float3(0,_Radius + _PosHeight,_PosZMax/2),90);
						v.vertex = lerp(temp,init,(_Lerp - 0.5)*2);
					}
				}
				v.uv.x = 1 - v.uv.x;
				v2f o;
				o.vertex = UnityObjectToClipPos(v.vertex);
				float s;
				float c;
				sincos(radians(90),s,c);
				float2x2 rotate = {
				c,-s,
				s,c,
				};
				o.uv = mul(v.uv,rotate);
				return o;
			}
			
			fixed4 frag (v2f i) : SV_Target
			{
				fixed4 col = tex2D(_SecTex, i.uv);
				return col;
			}
			ENDCG
		}

	}
}
