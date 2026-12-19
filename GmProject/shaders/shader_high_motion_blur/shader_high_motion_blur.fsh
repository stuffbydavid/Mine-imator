#define CPP_SAMPLE_BASE_MIP
#define MAX_SAMPLES 32

uniform sampler2D uDepthBuffer;
uniform mat4 uProjMatrix;
uniform vec2 uScreenSize;
uniform float uStrength;
uniform int uSamples;

varying vec2 vTexCoord;

#pragma shady: inline(common_util.DEPTH_RECONSTRUCT_LIB)

void main()
{
	float depth = texture2D(uDepthBuffer, vTexCoord).r;
	vec3 viewPos = posFromBuffer(vTexCoord, depth);

	// Reproject through the camera at the other end of the motion estimate
	vec4 sampleClip = uProjMatrix * vec4(viewPos, 1.0);

	if (sampleClip.w > 0.001)
	{
		vec2 sampleUv = (sampleClip.xy / sampleClip.w) * vec2(0.5, -0.5) + 0.5;
		vec2 velocity = (sampleUv - vTexCoord) * uScreenSize * uStrength;
		float len = length(velocity);

		if (len > 0.5)
		{
			vec2 streak = velocity * min(1.0, 48.0 / len) / uScreenSize;
			vec4 color = vec4(0.0);

			for (int i = 0; i < MAX_SAMPLES; i++)
			{
				if (i >= uSamples)
					break;

				float position = float(i) / float(uSamples - 1) - 0.5;
				color += texture2D(gm_BaseTexture, vTexCoord + streak * position);
			}

			gl_FragColor = color / float(uSamples);
			return;
		}
	}

	gl_FragColor = texture2D(gm_BaseTexture, vTexCoord);
}
