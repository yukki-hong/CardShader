Shader "Custom/CardShaders/Parallax"
{
    Properties
    {
        [Space(50)]
        _MainTex ("Texture", 2D) = "white" {}
        _MainDepth ("MainTex Depth", Float) = 1.0
        
        [Space(50)]
        _BackgroundTex("BackgroundTex", 2D) = "white" {}
        _BgDepth ("BgTex Depth", Float) = 2.0
        _FlowVector2AndSpeed("Flow Speed", Vector) = (0,0,0,0)
        
        [Space(50)]
        _FrameTex("FrameTextrue", 2D) = "white" {}
        _Light("Light ", Float) = 1.0
        _FrameSpeed("Light Speed", Float) = 1.0
        
        [Space(50)]
        _BackTex("BackTex", 2D) = "white" {}
    }
    SubShader
    {
        Cull Off
        Tags { "RenderType"="Opaque" }
        LOD 100

        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "include/ParallaxCardCommon.hlsl"
            
            SAMPLER(sampler_MainTex);
            TEXTURE2D(_MainTex);
            float4 _MainTex_ST;
            float _MainDepth;

            SAMPLER(sampler_BackgroundTex);
            TEXTURE2D(_BackgroundTex);
            float4 _BackgroundTex_ST;
            float _BgDepth;
            vector _FlowVector2AndSpeed;
            
            SAMPLER(sampler_FrameTex);
            TEXTURE2D(_FrameTex);
            float4 _FrameTex_ST;
            float _Light;
            float _FrameSpeed;
            
            SAMPLER(sampler_BackTex);
            TEXTURE2D(_BackTex);
            float4 _BackTex_ST;
 
            V2FData vert (VertexData v)
            {
                V2FData o;
                
                o.pos = TransformObjectToHClip(v.vertex);
                o.pos_ws = TransformObjectToWorld(v.vertex);
                o.normal_ws = normalize(TransformObjectToWorldNormal(v.normal));
                o.tangent_ws = normalize(TransformObjectToWorldDir(v.tangent));
                o.bitangent_ws = normalize(cross(o.normal_ws, o.tangent_ws))* v.tangent.w;
                // v.uv * _MainTex_ST.xy + _MainTex_ST.zw 
                o.uv = v.uv;
                
                return o;
            }


            float2 CaculateDepthUV(float depth, float3 view_dir, float2 uv)
            {
                float cos = dot(normalize(view_dir), float3(0,0,-1));
                float view_depth = depth / cos;
                float2 depth_uv = uv.xy + view_depth* normalize(view_dir).xy;

                return depth_uv.xy;
            }
            
            float4 frag (V2FData i, float facing :VFACE) : SV_Target
            {
                // 卡牌背面
                if (facing < 0)
                {
                    i.uv.x = 1 - i.uv.x;
                    float4 col = SAMPLE_TEXTURE2D(_BackTex, sampler_BackTex, i.uv);
                    return col;
                }

                // 顶点位置对应的切向变换矩阵
                float3 bitangent_ws = normalize(i.bitangent_ws);
                float3 normal_ws = normalize(i.normal_ws);
                float3 tangent_ws = normalize(i.tangent_ws);
                
                float3x3 tbn_ts_ws = float3x3(tangent_ws, bitangent_ws, normal_ws);
                // 在切线空间下的视角向量
                float3 view_dir = normalize(GetCameraPositionWS().xyz - i.pos_ws.xyz );
                float3 view_dir_ws = mul(tbn_ts_ws, view_dir);

                // 深度uv变换
                float2 depth_bg_uv = CaculateDepthUV(_BgDepth, view_dir_ws, i.uv);
                float2 depth_main_uv = CaculateDepthUV(_MainDepth, view_dir_ws, i.uv);
                depth_bg_uv += -_FlowVector2AndSpeed.xy * _Time.y * _FlowVector2AndSpeed.z;
                
                // 纹理采样
                float4 bg_col = SAMPLE_TEXTURE2D(_BackgroundTex,sampler_BackgroundTex,  TRANSFORM_TEX(depth_bg_uv, _BackgroundTex));
                float4 col = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, TRANSFORM_TEX(depth_main_uv, _MainTex));
                col = lerp(bg_col, col, col.a);
                
                float4 frame_col = SAMPLE_TEXTURE2D(_FrameTex, sampler_FrameTex, TRANSFORM_TEX(i.uv, _FrameTex));
                // 外框呼吸效果
                
                float w = 2*PI*_FrameSpeed;
                frame_col =frame_col * _Light * max(sin(w*_Time.y ), 0.5) ; 

                return col + frame_col;
            }
            ENDHLSL
        }
    }
}
