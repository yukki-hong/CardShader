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

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float2 main_uv : TEXCOORD0;
                float2 frame_uv : TEXCOORD1;
                float2 background_uv :TEXCOORD2;
                float2 back_uv : TEXCOORD3;
                float4 pos : SV_POSITION;
            };
            
            SAMPLER(sampler_MainTex);
            TEXTURE2D(_MainTex);
            float4 _MainTex_ST;
            float _MainDepth;

            SAMPLER(sampler_BackgroundTex);
            TEXTURE2D(_BackgroundTex);
            float4 _BackgroundTex_ST;
            float _BgDepth;
            
            SAMPLER(sampler_FrameTex);
            TEXTURE2D(_FrameTex);
            float4 _FrameTex_ST;
            float _Light;
            float _FrameSpeed;
            
            SAMPLER(sampler_BackTex);
            TEXTURE2D(_BackTex);
            float4 _BackTex_ST;
 
            v2f vert (appdata v)
            {
                v2f o;
                o.pos = TransformObjectToHClip(v.vertex);
                // v.uv * _MainTex_ST.xy + _MainTex_ST.zw 
                o.main_uv = TRANSFORM_TEX(v.uv, _MainTex);
                o.frame_uv = TRANSFORM_TEX(v.uv, _FrameTex);
                o.background_uv = TRANSFORM_TEX(v.uv, _BackgroundTex);
                o.back_uv = TRANSFORM_TEX(v.uv, _BackTex);
                
                return o;
            }

            float4 frag (v2f i, float facing :VFACE) : SV_Target
            {
                
                if (facing < 0)
                {
                    i.back_uv.x = 1 - i.back_uv.x;
                    float4 col = SAMPLE_TEXTURE2D(_BackTex, sampler_BackTex, i.back_uv);
                    return col;
                }
                
                float4 bg_col = SAMPLE_TEXTURE2D(_BackgroundTex,sampler_BackgroundTex,  i.background_uv);
                float4 col = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.main_uv);
                col = lerp(bg_col, col, col.a);
                float4 frame_col = SAMPLE_TEXTURE2D(_FrameTex, sampler_FrameTex, i.frame_uv);
                float w = 2*PI / _FrameSpeed;
                return col + frame_col * _Light * max(sin(w*_Time.y ), 0.5) ;
            }
            ENDHLSL
        }
    }
}
