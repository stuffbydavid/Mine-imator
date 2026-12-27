#define CPP_SAMPLE_BASE_MIP
#define OUTLINE_SIZE 2.4
#define BLUR_SIZE 3

uniform vec2 uTexSize;
uniform vec4 uColor;

varying vec2 vTexCoord;

void main()
{
	// Skip pixels with no edge nearby
	float nearby = 0.0;
	for (int i = 0; i < 4; i++)
	{
		for (int j = 0; j < 4; j++)
			nearby += texture2D(gm_BaseTexture, vTexCoord + (vec2(float(i), float(j)) * 2.0 - 2.5) / uTexSize).a;
	}
	
	if (nearby <= 0.0 || nearby > 15.99)
		discard;
	
	// Blur the highlight
	float highlight = 0.0;
	float total = 0.0;
	for (int x = -BLUR_SIZE; x <= BLUR_SIZE; x++)
	{
		for (int y = -BLUR_SIZE; y <= BLUR_SIZE; y++)
		{
			vec2 off = vec2(float(x), float(y));
			float weight = exp(-0.5 * dot(off, off));
			if (texture2D(gm_BaseTexture, vTexCoord + off / uTexSize).a > 0.0)
				highlight += weight;
			
			total += weight;
		}
	}
	
	// Convert blur to distance from the edge
	highlight = clamp(highlight / total, 0.00001, 0.99999);
	float dist = log((1.0 - highlight) / highlight) / 1.9;
	
	float alpha = clamp(OUTLINE_SIZE + 0.5 - dist, 0.0, 1.0) * clamp(dist + 0.5, 0.0, 1.0);
	if (alpha <= 0.0)
		discard;
	
	gl_FragColor = vec4(uColor.rgb, uColor.a * alpha);
}
