/// @desc Disables material mapping and resets surface values.

function render_set_material_none()
{
	render_set_uniform_int(e_uniform.MATERIAL_FORMAT, e_material.FORMAT_NONE)
	render_set_uniform(e_uniform.ROUGHNESS, 1)
	render_set_uniform(e_uniform.METALLIC, 0)
	render_set_uniform(e_uniform.EMISSIVE, 0)
	render_set_uniform(e_uniform.NORMAL_STRENGTH, 1)
	
	shader_uniform_roughness = 1
	shader_uniform_metallic = 0
	shader_uniform_emissive = 0
}
