/// @desc Updates the block vertex buffers of the given template.

function temp_update_block()
{
	if (type = e_temp_type.SCENERY)
	{
		with (obj_timeline)
			if (temp = other.id && (array_length(blocks_added) > 0 || array_length(block_meshes_edit) > 0))
				tl_update_block_meshes()

		return 0
	}

	if (block_repeat_enable)
		block_meshes_num = vec3(ceil(block_repeat[Y] / block_mesh_size), ceil(block_repeat[X] / block_mesh_size), ceil(block_repeat[Z] / block_mesh_size))
	else
		block_meshes_num = vec3(1)

	block_meshes_start()

	with (mc_builder)
	{
		build_single_block = mc_assets.block_name_map[?other.block_name]
		build_single_stateid = block_get_state_id(build_single_block, other.block_state)
		
		if (other.block_repeat_enable)
		{
			build_size[X] = other.block_repeat[Y]
			build_size[Y] = other.block_repeat[X]
			build_size[Z] = other.block_repeat[Z]
		}
		else
			build_size = vec3(1)
		
		build_randomize = other.block_randomize
		build_transform = other.block_transform
		
		// Keep the source orientation when generating scenery parts
		if (other.part_of != null)
		{
			build_transform = true
			if (build_single_block != null && build_single_block.timeline)
				build_transform = build_single_block.tl_build_transform

			other.block_transform = build_transform
		}
		
		builder_start()
		builder_spawn_threads(1)
		
		with (thread_list[|0])
		{
			// Set models
			for (var p = 0; p < build_size_total; p++)
			{
				builder_thread_set_pos(p)
				builder_set_model()
			}
		}
		
		builder_combine_threads()
		
		builder_spawn_threads(1)
		
		with (thread_list[|0])
		{
			// Generate
			for (var p = 0; p < build_size_total; p++)
			{
				builder_thread_set_pos(p)
				builder_generate()
			}
		}
		
		builder_combine_threads()
		
		builder_done()
		
		build_randomize = false
		build_single_block = null
		build_single_stateid = 0
	}

	block_meshes_done()
	
	with (obj_timeline)
		if (temp = other.id)
			tl_update_render_blocks_transparent()
}
