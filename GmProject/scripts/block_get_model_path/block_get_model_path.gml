/// CppSeparate StringType block_get_model_path(StringType, IntType)
/// @desc Returns the asset path of a namespaced block model.
/// @arg model
/// @arg [packresource]

function block_get_model_path(model, packres = null)
{
	return mc_models_directory + string_replace(model, "minecraft:", "") + ".json"
}
