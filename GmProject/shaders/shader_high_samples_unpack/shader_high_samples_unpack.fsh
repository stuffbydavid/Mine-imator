uniform sampler2D uSamples;

uniform float uSamplesStrength;
uniform int uRenderBackground;
uniform int uTonemapper;
uniform float uExposure;
uniform float uGamma;

#pragma shady: inline(common_color.TONEMAP_LIB)

varying vec2 vTexCoord;

void main()
{
	vec4 result = texture2D(uSamples, vTexCoord) * uSamplesStrength;
	
	if (uRenderBackground > 0)
		result.a = 1.0;
	
	if (uTonemapper >= 0)
	{
		float coverage = result.a;
		result.rgb = coverage > 0.0 ? applyToneMapper(result.rgb / coverage, uTonemapper, uExposure, uGamma) * coverage : vec3(0.0);
	}

	gl_FragColor = result;
}
