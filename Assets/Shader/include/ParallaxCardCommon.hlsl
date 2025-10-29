#ifndef ParallaxCardCommon
#define ParallaxCardCommon

struct VertexData
{
    float4 vertex : POSITION;
    float2 uv : TEXCOORD0;
    float3 normal :NORMAL;
    float4 tangent: TANGENT;
};

struct V2FData
{
    float2 uv : TEXCOORD0;
    float4 pos : SV_POSITION;
    float3 pos_ws: TEXCOORD1;
    float3 normal_ws :NORMAL;
    float3 tangent_ws :TANGENT;
    float3 bitangent_ws: TEXCOORD2;
};

#endif
