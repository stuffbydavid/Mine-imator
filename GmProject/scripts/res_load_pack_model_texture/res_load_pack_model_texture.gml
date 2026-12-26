/// CppSeparate IntType res_load_pack_model_texture(StringType, IntType)
/// @desc Reuses identical model textures within the pack.

function res_load_pack_model_texture(filename, sharedtextures)
{
	return texture_create_square(filename)
}
