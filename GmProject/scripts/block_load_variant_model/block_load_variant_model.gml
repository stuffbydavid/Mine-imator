/// @arg map
/// @arg block
/// @arg [packresource]

function block_load_variant_model(map, block, packres = null)
{
	if (!ds_map_valid(map) || !is_string(map[?"model"]))
	{
		log("Missing parameter \"model\"")
		return false
	}
	
	// Model
	var blockmodel = block_load_model_file(block_get_model_path(map[?"model"], packres), null, packres);
	
	if (!blockmodel)
		return false
	
	// Rotation
	var rot = vec3(0, 0, 0);
	if (!is_undefined(map[?"x"]))
		rot[X] = mod_fix(snap(map[?"x"], 90) mod 360, 360)
	if (!is_undefined(map[?"y"]))
		rot[Z] = mod_fix(snap(map[?"y"], 90) mod 360, 360)
	if (!is_undefined(map[?"z"]))
		rot[Y] = mod_fix(snap(map[?"z"], 90) mod 360, 360)
	
	// UV lock
	var uvlock = false;
	if (is_bool(map[?"uvlock"]))
		uvlock = map[?"uvlock"]
	else if (is_string(map[?"uvlock"]))
		uvlock = (map[?"uvlock"] = "true")

	// Block timelines rotate the default model without UV lock
	if (block.timeline && block.tl_model_name = "" && !block.tl_model_double)
		uvlock = false
		
	// Weight
	var weight = 1;
	if (!is_undefined(map[?"weight"]))
		weight = map[?"weight"]
	total_weight += weight
	
	model_state_obj = other
	
	var fallbackcolor = undefined;
	if (packres != null)
	{
		var texname = "block/" + filename_new_ext(other.name, "");
		fallbackcolor = mc_assets.block_texture_color_map[?texname]
		if (is_undefined(fallbackcolor))
			fallbackcolor = mc_assets.block_texture_color_map[?texname + "_top"]
	}

	var leaves = (block.type = "leaves");
	if (packres != null && packres.block_model_load_list != null) // Queue model for loading
		ds_list_add(packres.block_model_load_list, [ blockmodel, id, model_amount, rot, uvlock, weight, leaves, fallbackcolor ])
	else
	{
		// Create model for rendering
		var previewcolors, rendermodel;
		previewcolors = (packres = null)
		rendermodel = block_load_render_model(blockmodel, rot, uvlock, false, weight, null, previewcolors, packres, fallbackcolor)

		if (leaves)
			rendermodel.opaque = block_load_render_model(blockmodel, rot, uvlock, true, weight, null, previewcolors, packres, fallbackcolor)

		model[model_amount] = rendermodel
	}

	model_amount++
	
	return true
}
