#define CPP_SAMPLE_BASE_MIP
#define MAX_SAMPLES 32
#define MAX_LENGTH 0.5 // Fraction of the image height
#define MIN_DEPTH 0.05 // Fraction of the surface depth

uniform sampler2D uDepthBuffer;
uniform mat4 uProjMatrix;
uniform vec2 uScreenSize;
uniform float uStrength;
uniform int uSamples;

varying vec2 vTexCoord;

#pragma shady: inline(common_util.DEPTH_BUFFER_LIB)
#pragma shady: inline(common_util.DEPTH_RECONSTRUCT_LIB)
#pragma shady: inline(common_util.BLUE_NOISE_SAMPLING_LIB)

// Get the blur of a surface in pixels from the camera at the other end of the motion estimate
vec2 getVelocity(vec2 coord, float depth)
{
	vec3 viewPos = posFromBuffer(coord, depth);
	vec4 clipPos = uProjMatrix * vec4(viewPos, 1.0);
	float minDepth = viewPos.z * MIN_DEPTH;

	// Stop before the surface passes behind the camera
	if (clipPos.w < minDepth)
	{
		vec4 startPos = vec4(coord.x * 2.0 - 1.0, 1.0 - coord.y * 2.0, 0.0, 1.0) * viewPos.z;
		clipPos = mix(startPos, clipPos, (viewPos.z - minDepth) / (viewPos.z - clipPos.w));
	}

	vec2 endCoord = (clipPos.xy / clipPos.w) * vec2(0.5, -0.5) + 0.5;
	return (endCoord - coord) * uScreenSize * uStrength;
}

// Get how far a closer surface moves compared to the blurred one
float getRelativeMovement(vec2 coord, float surfaceDepth, float blurredDepth)
{
	vec2 surfaceVelocity = getVelocity(coord, surfaceDepth);
	vec2 blurredVelocity = getVelocity(coord, blurredDepth);
	return abs(dot(surfaceVelocity, blurredVelocity)) / max(dot(blurredVelocity, blurredVelocity), 0.0001);
}

void main()
{
	float depth = readDepth(vTexCoord);
	vec4 baseColor = texture2D(gm_BaseTexture, vTexCoord);
	vec2 velocity = getVelocity(vTexCoord, depth);
	float velocityLength = length(velocity);

	if (velocityLength <= 0.5)
	{
		gl_FragColor = baseColor;
		return;
	}

	float lengthScale = min(1.0, uScreenSize.y * MAX_LENGTH / velocityLength);
	vec2 streak = velocity * lengthScale / uScreenSize;
	float jitter = sampleBlueNoise(vTexCoord * uScreenSize).r;

	// Keep the current color if every sample is skipped
	vec4 colorSum = baseColor * 0.001;
	float weightSum = 0.001;

	for (int i = 0; i < MAX_SAMPLES; i++)
	{
		if (i >= uSamples)
			break;

		float offset = (float(i) + jitter) / float(uSamples) - 0.5;
		vec2 sampleCoord = clamp(vTexCoord + streak * offset, 0.0, 1.0);
		float sampleDepth = readDepth(sampleCoord);
		float weight = 1.0;

		// Skip closer surfaces that don't move far enough to reach this pixel
		if (sampleDepth < depth)
		{
			float reach = getRelativeMovement(sampleCoord, sampleDepth, depth) / lengthScale;
			weight = clamp((reach - abs(offset) * 2.0) * 10.0 + 1.0, 0.0, 1.0);
		}

		colorSum += texture2D(gm_BaseTexture, sampleCoord) * weight;
		weightSum += weight;
	}

	gl_FragColor = colorSum / weightSum;
}
