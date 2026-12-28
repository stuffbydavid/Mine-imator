#define CPP_SAMPLE_BASE_MIP

varying vec2 vTexCoord;

uniform sampler2D uDepthBuffer;
uniform sampler2D uNormalBuffer;
uniform sampler2D uMaterialBuffer;
uniform sampler2D uSourceBuffer;
uniform sampler2D uMask;

uniform vec2 uRayDataSize;
uniform float uRadius;
uniform float uBlurSize;
uniform float uStrength;

uniform int uSampleAmount;
uniform vec2 uSamples[25];

#pragma shady: inline(common_util.DEPTH_BUFFER_LIB)
#pragma shady: inline(common_util.DEPTH_RECONSTRUCT_LIB)
#pragma shady: inline(common_util.NORMAL_BUFFER_LIB)
#pragma shady: inline(common_util.NEIGHBOR_FILTER_LIB)
#pragma shady: inline(common_util.INDIRECT_FILTER_LIB)

vec3 getRayLight(vec2 coord)
{
	vec3 ray = texture2D(gm_BaseTexture, coord).xyz;
	
	if (ray.z <= 0.0 || isDepthBackground(readDepth(ray.xy)))
		return vec3(0.0);
	
	return texture2D(uSourceBuffer, ray.xy).rgb * ray.z;
}

vec3 resolveIndirect(float depth, float response)
{
	vec3 normal = unpackNormal(texture2D(uNormalBuffer, vTexCoord));
	vec3 pos = posFromBuffer(vTexCoord, depth);
	vec2 pixel = vTexCoord * uRayDataSize;
	vec2 center = floor(pixel) + 0.5;
	vec3 light = vec3(0.0);
	float total = 0.0;
	
	for (int i = 0; i < 25; i++)
	{
		if (i >= uSampleAmount)
			break;
		
		// Fade with distance to blend smoothly between rays
		vec2 tap = center + uSamples[i];
		vec2 coord = tap / uRayDataSize;
		vec2 falloff = 1.0 - smoothstep(vec2(0.0), vec2(uRadius), abs(tap - pixel));
		float weight = falloff.x * falloff.y * getNeighborSurfaceWeight(coord, pos, normal);
		float neighbor = getDiffuseResponse(texture2D(uMaterialBuffer, coord).rgb);
		weight *= getIndirectMaterialWeight(response, neighbor);
		
		// Include rays that missed to keep the average correct
		if (weight > 0.0)
		{
			light += getRayLight(coord) * weight;
			total += weight;
		}
	}
	
	return light / max(total, 0.00001);
}

void main()
{
	float depth = readDepth(vTexCoord);
	float response = getDiffuseResponse(texture2D(uMaterialBuffer, vTexCoord).rgb);
	vec3 light = vec3(0.0);
	
	if (!isDepthBackground(depth) && response > 0.001)
		light = resolveIndirect(depth, response);
	
	// Let the blur apply the diffuse response and strength after filtering
	if (uBlurSize > 0.0)
		gl_FragColor = vec4(light, response);
	else
		gl_FragColor = vec4(light * response * uStrength, texture2D(uMask, vTexCoord).a);
}
