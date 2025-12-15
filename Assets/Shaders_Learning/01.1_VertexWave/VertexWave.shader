Shader "Custom/VertexWave"
{
    Properties
    {
        _Color("Main Color", Color) = (1, 1, 1, 1)
        _Amplitude ("Wave Amplitude", Float) = 0.2
        _Frequency ("Wave Frequency", Float) = 2.0
        _Speed ("Wave Speed", Float) = 1.0
        // _Choice("Select from 0 to 3", Int)
    }

    SubShader
    {
        Tags { "RenderType" = "Transparent" "Queue" = "Transparent" }
        LOD 100

        Pass
        {
            Blend SrcAlpha OneMinusSrcAlpha // allow transparency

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
                float4 pos : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            // Properties
            float4 _Color;
            float _Amplitude;
            float _Frequency;
            float _Speed;

            // Simplex noise implementation for Unity HLSL (2D)
            float2 mod289(float2 x) { return x - floor(x * (1.0 / 289.0)) * 289.0; }
            float3 mod289(float3 x) { return x - floor(x * (1.0 / 289.0)) * 289.0; }
            float3 permute(float3 x) { return mod289(((x*34.0)+1.0)*x); }

            float snoise(float2 v)
            {
                const float4 C = float4(0.211324865,  // (3.0-sqrt(3.0))/6.0
                                        0.366025404,  // 0.5*(sqrt(3.0)-1.0)
                                       -0.577350269,  // -1.0 + 2.0 * C.x
                                        0.024390243); // 1.0 / 41.0

                // First corner
                float2 i  = floor(v + dot(v, C.yy));
                float2 x0 = v - i + dot(i, C.xx);

                // Other corners
                float2 i1 = (x0.x > x0.y) ? float2(1.0, 0.0) : float2(0.0, 1.0);
                float2 x1 = x0.xy - i1 + 1.0 * C.xx;
                float2 x2 = x0.xy - 1.0 + 2.0 * C.xx;

                // Permutations
                i = mod289(i);
                float3 p = permute(permute(
                            i.y + float3(0.0, i1.y, 1.0))
                          + i.x + float3(0.0, i1.x, 1.0));

                float3 x_ = frac(p * C.w) * 2.0 - 1.0;
                float3 h = abs(x_) - 0.5;
                float3 ox = floor(x_ + 0.5);
                float3 a0 = x_ - ox;

                // Gradients
                float2 g0 = float2(a0.x, h.x);
                float2 g1 = float2(a0.y, h.y);
                float2 g2 = float2(a0.z, h.z);

                float3 t = max(0.5 - float3(dot(x0,x0), dot(x1,x1), dot(x2,x2)), 0.0);
                float3 t2 = t * t;
                float3 t4 = t2 * t2;

                float n = dot(t4, float3(dot(g0,x0), dot(g1,x1), dot(g2,x2)));

                return 70.0 * n;
            }

            v2f vert (appdata v)
            {
                v2f o;

                // Move vertex up/down using sine wave
                // float wave = sin(v.vertex.x * _Frequency + _Time.y * _Speed) * _Amplitude;
                // v.vertex.y += wave;


                // horizontal sin wave
                // v.vertex.x += sin(v.vertex.y * _Frequency + _Time.y * _Speed) * _Amplitude;

                // circular ripple
                // float dist = length(v.vertex.xz);
                // v.vertex.y += sin(dist * _Frequency - _Time.y * _Speed) * _Amplitude;


                // noise based wobble
                float noise = snoise(v.vertex.xz * _Frequency + _Time.y * _Speed);
                v.vertex.y += noise * _Amplitude;


                o.pos = TransformObjectToHClip(v.vertex);
                o.uv = v.uv;
                return o;
            }

            half4 frag(v2f IN) : SV_Target
            {
                float r = (sin(_Time.y) * 0.5) + 0.5; // remap [-1,1] -> [0,1]
                float g = (cos(_Time.y) * 0.5) + 0.5;
                return float4(r, g, 0.5, 1);
            }
            ENDHLSL
        }
    }
}
