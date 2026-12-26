/// @desc Renders to a depth buffer for orthographic rendering.
/// CppOnly #define CPP_DEPTH_ONLY 1

attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec2 in_TextureCoord;
attribute vec4 in_Custom;
attribute vec3 in_Tangent;

uniform float uNear; // static
uniform float uFar; // static

varying vec3 vPosition;
varying vec2 vTexCoord;
varying float vDepth;
varying vec4 vColor;

uniform vec4 uBlendColor;

// Texture
uniform vec2 uTextureOffset;

#pragma shady: inline(common_position.WORLD_POSITION_LIB)

#ifndef CPP_DEPTH_ONLY
	#pragma shady: inline(common_position.CLIP_POSITION_LIB)
#endif

void main()
{
	vPosition = getWorldPosition(in_Position, in_Custom);
	vTexCoord = in_TextureCoord + uTextureOffset;
	
	/// CppOnly gl_Position = gm_Matrices[MATRIX_VIEW_PROJECTION] * vec4(vPosition, 1.0);
	#ifndef CPP_DEPTH_ONLY
		gl_Position = getClipPosition(vPosition);
	#endif
	vDepth = gl_Position.z;
	
	vColor = uBlendColor * getVertexColor(in_Custom);
}
