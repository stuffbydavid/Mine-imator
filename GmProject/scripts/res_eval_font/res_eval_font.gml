/// @desc Evaluates a font resource, falling back to the default Minecraft font.
/// @arg resource

function res_eval_font(res)
{
	res = res_eval(res)
	return font_exists(res.font) ? res : mc_res
}
