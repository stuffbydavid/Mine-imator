uniform sampler2D uTexture; // static

uniform vec3 uEye; // static
uniform float uNear; // static
uniform float uFar; // static

varying vec3 vPosition;
varying vec2 vTexCoord;
varying vec4 vColor;

#pragma shady: inline(common_material.ALPHA_DISCARD_LIB)

void main()
{
	vec2 tex = vTexCoord;
	vec4 col = texture2D(uTexture, tex) * vColor;
	if (col.a < 0.001)
		discard;

	handleAlphaDiscard(vPosition, col);
	
	gl_FragColor = vec4((distance(vPosition, uEye) - uNear) / (uFar - uNear));
}
