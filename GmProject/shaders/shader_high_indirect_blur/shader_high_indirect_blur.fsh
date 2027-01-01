#define CPP_SAMPLE_BASE_MIP
#define SAMPLES 16
#define KERNEL_RADIUS 5.0

varying vec2 vTexCoord;

uniform sampler2D uDepthBuffer;
uniform sampler2D uNormalBuffer;
uniform sampler2D uMask;
uniform vec2 uScreenSize;
uniform float uSamples;
uniform float uBlurSize;
uniform float uStrength;

#pragma shady: inline(common_util.DEPTH_BUFFER_LIB)
#pragma shady: inline(common_util.BLUE_NOISE_SAMPLING_LIB)
#pragma shady: inline(common_util.DEPTH_RECONSTRUCT_LIB)
#pragma shady: inline(common_util.NORMAL_BUFFER_LIB)
#pragma shady: inline(common_util.NEIGHBOR_FILTER_LIB)
#pragma shady: inline(common_util.INDIRECT_FILTER_LIB)
#pragma shady: inline(common_constants.MATH)

vec3 filterIndirect(vec4 center, float depth)
{
	vec3 normal = unpackNormal(texture2D(uNormalBuffer, vTexCoord));
	vec3 pos = posFromBuffer(vTexCoord, depth);
	
	// Sample a randomly rotated spiral, using fewer and closer taps as samples accumulate
	vec2 noise = sampleBlueNoise(vTexCoord * uScreenSize).gb;
	float angle = noise.x * TWO_PI;
	vec2 dir = vec2(cos(angle), sin(angle));
	float count = clamp(ceil(float(SAMPLES) / sqrt(sqrt(0.5 + 0.5 * uSamples))), 4.0, float(SAMPLES));
	float radius = KERNEL_RADIUS * uBlurSize;
	
	// Track the two brightest taps to find isolated bright pixels
	vec3 luma = vec3(0.2126, 0.7152, 0.0722);
	vec3 peakColor = center.rgb;
	float peak = dot(center.rgb, luma);
	float second = 0.0;
	vec3 color = center.rgb;
	float total = 1.0;
	
	for (int i = 0; i < SAMPLES; i++)
	{
		if (float(i) >= count)
			break;
		
		float ring = float(i) + 0.5 + (noise.y - 0.5) * 0.5;
		vec2 offset = dir * (radius * sqrt(ring / float(SAMPLES)));
		
		// Rotate by the golden angle
		dir = -0.73736888 * dir + 0.67549029 * vec2(-dir.y, dir.x);
		
		// Snap to the pixel center to match the depth buffer
		vec2 coord = (floor(vTexCoord * uScreenSize + offset) + 0.5) / uScreenSize;
		float weight = getNeighborSurfaceWeight(coord, pos, normal);
		
		// A divergent continue here can hang AMD's Direct3D driver
		if (weight >= 0.001)
		{
			vec4 tap = texture2D(gm_BaseTexture, coord);
			weight *= getIndirectMaterialWeight(center.a, tap.a) * exp2(-ring / count);
			float brightness = dot(tap.rgb, luma);
			
			if (weight > 0.0)
			{
				second = max(second, min(peak, brightness));
				
				if (brightness > peak)
				{
					peak = brightness;
					peakColor = tap.rgb * weight;
				}
				
				color += tap.rgb * weight;
				total += weight;
			}
		}
	}
	
	// Limit isolated bright pixels
	float limit = max(8.0, 4.0 * second);
	
	if (peak > limit && total > 2.0)
	{
		float excess = 1.0 - limit / peak;
		color -= peakColor * (excess * excess);
	}
	
	return color / total;
}

void main()
{
	float depth = readDepth(vTexCoord);
	
	if (isDepthBackground(depth))
		discard;
	
	vec4 center = texture2D(gm_BaseTexture, vTexCoord);
	vec3 light = vec3(0.0);
	
	// Alpha contains the diffuse response
	if (center.a > 0.001)
		light = filterIndirect(center, depth) * center.a * uStrength;
	
	gl_FragColor = vec4(light, texture2D(uMask, vTexCoord).a);
}
