#define SAMPLES 12

varying vec2 vTexCoord;

uniform sampler2D uDepthBuffer;
uniform sampler2D uNormalBuffer;
uniform sampler2D uMaterialBuffer;
uniform sampler2D uNoiseBuffer;

uniform mat4 uProjMatrix;

uniform vec2 uScreenSize;
uniform float uNoiseSize;

uniform vec3 uKernel[SAMPLES];
uniform float uRadius;
uniform float uPower;
uniform vec4 uColor;

#pragma shady: inline(common_constants.MATH)
#pragma shady: inline(common_util.TBN_LIB)
#pragma shady: inline(common_util.DEPTH_BUFFER_LIB)
#pragma shady: inline(common_util.NORMAL_BUFFER_LIB)
#pragma shady: inline(common_util.DEPTH_RECONSTRUCT_LIB)

float getSSAOstrength(vec2 uv, float emissive)
{
	return (1.0 - clamp(emissive, 0.0, 1.0)) * texture2D(uMaterialBuffer, uv).a;
}

void main()
{
	// Perform alpha test to ignore background
	float originDepth = readDepth(vTexCoord);
	if (isDepthBackground(originDepth))
		discard;
	
	// Get view space origin
	vec3 origin = posFromBuffer(vTexCoord, originDepth);
	
	// Get normal and origin strength
	vec4 originNormalData = texture2D(uNormalBuffer, vTexCoord);
	float originStrength = getSSAOstrength(vTexCoord, originNormalData.a);
	if (originStrength <= 0.0)
	{
		gl_FragColor = vec4(1.0);
		return;
	}
	
	// Get scaled radius
	float sampleRadius = uRadius * (1.0 - originDepth);
	
	// Get normal
	vec3 normal = normalize(unpackNormal(originNormalData));
	
	// Random angle from noise
	vec2 noiseScale = uScreenSize / uNoiseSize;
	float theta = texture2D(uNoiseBuffer, vTexCoord * noiseScale).r * TWO_PI;
	
	// Construct kernel basis matrix
	vec3 reference = (abs(normal.z) < 0.999 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0));
	mat3 kernelBasis = getTBN(normal, cross(reference, normal));
	vec3 tangent = kernelBasis * vec3(cos(theta), sin(theta), 0.0);
	kernelBasis = mat3(tangent, cross(tangent, normal), normal);
	
	// Calculate occlusion factor
	float occlusion = 0.0;
	float bias = originDepth * 50.0;
	float depthRange = uFar - uNear;
	for (int i = 0; i < SAMPLES; i++)
	{
		// Get sample position
		vec3 samplePos = origin + (kernelBasis * uKernel[i]) * sampleRadius;
		
		// Project sample position
		vec4 sampleScreen = uProjMatrix * vec4(samplePos, 1.0);
		vec2 sampleCoord = (sampleScreen.xy / sampleScreen.w) * 0.5 + 0.5;
		sampleCoord.y = 1.0 - sampleCoord.y;
		
		// Get linear view-space sample depth directly without inverse projection
		float sampleDepth = uNear + readDepth(sampleCoord) * depthRange;
		
		// Sample normal and strength with one normal buffer fetch
		vec4 sampleNormalData = texture2D(uNormalBuffer, sampleCoord);
		float sampleStrength = getSSAOstrength(sampleCoord, sampleNormalData.a);
		vec3 sampleNormal = unpackNormal(sampleNormalData);
		
		// Add occlusion if checks succeed
		float depthCheck = (sampleDepth <= (samplePos.z - bias)) ? 1.0 : 0.0;
		float rangeCheck = smoothstep(0.0, 1.0, sampleRadius / abs(origin.z - sampleDepth));
		float angleCheck = clamp((1.0 - dot(sampleNormal, normal)) * 2.0, 0.0, 1.0);
		occlusion += depthCheck * rangeCheck * sampleStrength * angleCheck;
	}
	
	// Raise to power
	occlusion = clamp(1.0 - pow(max(0.0, 1.0 - occlusion / float(SAMPLES)), uPower), 0.0, 1.0);
	
	// Apply strength
	occlusion *= originStrength;
	occlusion = clamp(occlusion, 0.0, 1.0);
	
	// Mix
	gl_FragColor = mix(vec4(1.0), uColor, occlusion);
}
