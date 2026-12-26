varying vec2 vTexCoord;

uniform sampler2D uDepthBuffer;
uniform sampler2D uNormalBuffer;
uniform sampler2D uMaterialBuffer;

uniform vec2 uScreenSize;

#pragma shady: inline(common_util.NORMAL_BUFFER_LIB)
#pragma shady: inline(common_util.BLUE_NOISE_SAMPLING_LIB)
#pragma shady: inline(common_util.DEPTH_BUFFER_LIB)
#pragma shady: inline(common_util.TBN_LIB)
#pragma shady: inline(common_util.MATH_FUNC_LIB)
#pragma shady: inline(common_constants.MATH)
#pragma shady: inline(common_raytrace.RAYTRACE_LIB)
#pragma shady: inline(common_raytrace.FOG_FALLBACK_LIB)
#pragma shady: inline(common_material.SAMPLE_GGX_LIB)

void main()
{
	float depth = readDepth(vTexCoord);
	
	// Sample receiver material
	vec3 materialData = texture2D(uMaterialBuffer, vTexCoord).rgb;
	
	// XY hit position, Z confidence, W fog fallback opacity (-1 if rejected)
	vec4 rayData = vec4(0.0);
	
	if (!isDepthBackground(depth) && materialData.r < 0.95)
	{
		// Sample buffers
		vec3 normal	= normalize(unpackNormal(texture2D(uNormalBuffer, vTexCoord)));
		vec3 noise	= sampleBlueNoise(vTexCoord * uScreenSize);
		
		// Calculate ray direction
		vec3 rayPos	 = posFromBuffer(vTexCoord, depth);
		vec3 viewDir = normalize(-rayPos);
		vec3 H = normal;
		
		if (materialData.r > 0.0)
		{
			vec3 reference = (abs(normal.z) < 0.999 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0));
			mat3 mat = getTBN(normal, cross(reference, normal));
			
			// mat[i] is a row in HLSL but a column in GLSL, so use transpose
			vec3 localView = transpose(mat) * viewDir;
			
			// Sample GGX VNDF
			H = normalize(mat * sampleGGXVNDF(noise.rg, localView, materialData.r));
		}
		
		vec3 rayDir = reflect(-viewDir, H);
		
		if (dot(normal, rayDir) > 0.0)
		{
			rayData.a = getFogFallback(rayPos, rayDir);

			// Drop raytrace precision with roughness
			float roughnessScale = mix(1.0, 0.25, percent(materialData.r, 0.0, 0.95));
			rayTrace(rayData.rgb, rayPos, rayDir, normal, noise.b, roughnessScale, true);
		}
		else
		{
			// Reject samples below the surface
			// Replacing them with the mirror direction creates a sharp reflection bias
			rayData.a = -1.0;
		}
	}
	
	gl_FragColor = rayData;
}
