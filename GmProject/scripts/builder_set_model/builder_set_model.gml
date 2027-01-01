/// @desc Sets the render model of the current block.
/// CppGen ArrRef build_pos
/// CppGen ArrRef build_size
/// CppGen ArrRef build_edge

function builder_set_model(ongeneration = false)
{
	// Read block coordinates once for this call
	var blockx, blocky, blockz, minx, miny, minz, sizex, sizey, sizez;
	blockx = build_pos[X]
	blocky = build_pos[Y]
	blockz = build_pos[Z]
	sizex = build_size[X]
	sizey = build_size[Y]
	sizez = build_size[Z]
	minx = 0
	miny = 0
	minz = 0

	if (build_edit)
	{
		minx = build_min_pos[X]
		miny = build_min_pos[Y]
		minz = build_min_pos[Z]
		sizex = build_max_pos[X]
		sizey = build_max_pos[Y]
		sizez = build_max_pos[Z]
	}
	
	block_current = builder_get_block(blockx, blocky, blockz)
	if (block_current = null)
		return 0
	
	block_state_id_current = builder_get_state_id(blockx, blocky, blockz)
	
	var model, ret;
	model = null
	ret = 0

	// Run a block-specific script that sets the state and returns 0,
	// or returns a render model/array of render models to use.
	if (block_current.set_script > -1)
	{
		if (!block_current.require_models || ongeneration || builder_mode = e_builder_mode.GET_CONNECT || builder_mode = e_builder_mode.RESOLVE_STATE)
		{
			build_edge[XP] = (blockx = sizex - 1)
			build_edge[XN] = (blockx = minx)
			build_edge[YP] = (blocky = sizey - 1)
			build_edge[YN] = (blocky = miny)
			build_edge[ZP] = (blockz = sizez - 1)
			build_edge[ZN] = (blockz = minz)

			if (build_edit)
			{
				for (var f = 0; f < block_faces; f++)
				{
					var neighbor = array_copy_1d(build_pos);
					neighbor[@(f div 2)] += 1 - 2 * (f mod 2)
					
					var othermodel = null;
					if (!build_edge[f])
						othermodel = builder_get_render_model(neighbor[X], neighbor[Y], neighbor[Z])

					if (othermodel != null)
						builder_set_neighbor_face(othermodel, f)
					else
					{
						block_face_full[@f] = false
						block_face_min_depth[@f] = null
					}
				}
			}
			
			ret = script_execute(block_current.set_script)
			if (ret != 0)
				model = ret
		}
		else
			ret = null
	}

	if (builder_mode = e_builder_mode.GET_CONNECT || builder_mode = e_builder_mode.RESOLVE_STATE)
		return ret

	var tlvalid = (mc_builder.block_tl_add && block_current.timeline && block_tl_map != null && ret != null);

	// Edit maps retain source IDs instead of collecting new timelines
	if (tlvalid && build_edit)
		tlvalid = (block_tl_map[?build_pos_index] = block_current.block_id)
	
	if (tlvalid && mc_builder.block_tl_types != null)
		tlvalid = array_contains(mc_builder.block_tl_types, block_current.tl_type)

	if (tlvalid && !build_edit && block_current.tl_type = "sign")
		tlvalid = (!is_undefined(mc_builder.block_text_front_map[?build_pos_index]) ||
					!is_undefined(mc_builder.block_text_back_map[?build_pos_index]))
	
	// Has timeline
	if (tlvalid && !block_current.tl_model_double)
	{
		if (!build_edit)
			block_tl_map[?build_pos_index] = [ block_current, block_state_id_current ]
	}
	else
	{
		if (tlvalid && block_current.tl_model_double && !build_edit)
			block_tl_map[?build_pos_index] = [ block_current, block_state_id_current ]
	
		// Look for the render model of the current state
		var statemodels = (ret = 0 ? block_get_state_models(block_current) : null);
		if (statemodels != null)
		{
			var modelobj = statemodels[block_state_id_current];
			if (modelobj != null && !is_undefined(modelobj))
			{
				var brightness, offset, offsetxy;
				brightness = block_current.state_id_emissive[block_state_id_current]
				offset = block_current.state_id_random_offset[block_state_id_current]
				offsetxy = block_current.state_id_random_offset_xy[block_state_id_current]
			
				// Multipart
				if (is_array(modelobj))
				{
					// Retained timeline cells hide only the model replaced by the timeline
					var hidemodel = tlvalid;
					if (block_current.tl_mesh && block_get_state_id_value(block_current, block_state_id_current, "visible") = "false")
						hidemodel = true

					model = []
					for (var i = 0; i < array_length(modelobj); i++)
					{
						if (hidemodel && modelobj[i].hide_model)
							continue

						var index = block_get_render_model(modelobj[i], brightness, offset, offsetxy);
						if (index > 0)
							array_add(model, index)
					}

					if (array_length(model) = 0)
						model = 0
				}
				// Single model
				else 
					model = block_get_render_model(modelobj, brightness, offset, offsetxy)
			}
		}

		if (model != null)
		{
			// Keep neighbor indices stable while scenery workers generate faces
			if (!build_edit && (is_array(model) || (ongeneration && builder_scenery)))
				block_render_model_multipart_map[?build_pos_index] = model
			else if (is_array(model))
				builder_add_render_model_multi_part(blockx, blocky, blockz, model)
			else
				builder_set_render_model(blockx, blocky, blockz, model)
		}
	}
	
	// Retain resolved connection states in the local edit palette
	if (build_edit && builder_mode = e_builder_mode.GENERATE && ongeneration)
		builder_set_state_id(blockx, blocky, blockz, block_state_id_current)

	return model
}
