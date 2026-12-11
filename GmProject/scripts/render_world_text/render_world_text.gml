/// @arg vertexbuffer
/// @arg texture
/// @arg facecamera
/// @arg resource
/// @arg outline

function render_world_text(vbuf, tex, facecamera, res, outline)
{
	res = res_eval_font(res)
	if (facecamera)
	{
		var mat, rotx, rotz;
		mat = matrix_get(matrix_world)
		rotx = -point_zdirection(mat[MAT_X], mat[MAT_Y], mat[MAT_Z], proj_from[X], proj_from[Y], proj_from[Z])
		rotz = 90 + point_direction(mat[MAT_X], mat[MAT_Y], proj_from[X], proj_from[Y])
		matrix_world_multiply_pre(matrix_build(0, 0, 0, rotx, 0, rotz, 1, 1, 1))
	}
	
	if (!res.font_minecraft)
	{
		var sca = 8 / 48;
		matrix_world_multiply_pre(matrix_build(0, 0, 0, 0, 0, 0, sca, 1, sca))
	}

	if (render_mode = e_render_mode.CLICK)
	{
		render_set_texture(null, spr_shape)
		vbuffer_render(vbuf[0])
		return 0
	}
	
	render_set_texture(null, tex[0])
	vbuffer_render(vbuf[0])
	
	if (outline != null)
	{
		render_set_uniform_color(e_uniform.BLEND_COLOR, outline, shader_blend_alpha)
		render_set_texture(null, tex[1])
		vbuffer_render(vbuf[1])
		render_set_uniform_color(e_uniform.BLEND_COLOR, shader_blend_color, shader_blend_alpha)
	}
}
