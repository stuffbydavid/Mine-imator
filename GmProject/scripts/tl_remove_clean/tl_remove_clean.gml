/// @desc Deletes timeline properties, used to help delete large hierarchies.

function tl_remove_clean()
{
	// Deselect
	tl_deselect()
	
	ds_list_delete_value(render_place_parent_list, id)
	
	if (is_array(render_depth_list))
		for (var i = 0; i < e_depth_list.amount; i++)
			ds_list_destroy(render_depth_list[i])
	
	render_list_default_update = true
	render_world_changed()
		
	// Remove from parent
	ds_list_delete_value(parent.tree_list, id)
	if (part_of != null)
		ds_list_delete_value(part_of.part_list, id)
		
	// Clear tree
	while (ds_list_size(tree_list) > 0)
		with (tree_list[|0])
			tl_remove_clean()
		
	ds_list_destroy(tree_list)
		
	if (part_list != null)
		ds_list_destroy(part_list)
		
	// Clear references
	if (type = e_tl_type.PATH_POINT)
		parent.path_update = true
		
	with (obj_template)
	{
		if (shape_tex = other.id)
			shape_tex = null
			
		if (shape_tex_material = other.id)
			shape_tex_material = null
			
		if (shape_tex_normal = other.id)
			shape_tex_normal = null
			
		if (type = e_temp_type.PARTICLE_SPAWNER && pc_spawn_region_path = other.id)
			pc_spawn_region_path = null
	}
		
	with (obj_bench_settings) 
	{
		if (shape_tex = other.id)
			shape_tex = null
			
		if (shape_tex_material = other.id)
			shape_tex_material = null
			
		if (shape_tex_normal = other.id)
			shape_tex_normal = null
	}
		
	with (obj_timeline)
	{
		var constraint_target_values = [ e_value.POS_TARGET, e_value.ROT_TARGET, e_value.SCALE_TARGET, e_value.COPY_BEND_TARGET ];
		var constraint_changed = false;
		for (var i = 0; i < array_length(constraint_target_values); i++)
		{
			var valueid = constraint_target_values[i];
			if (value[valueid] = other.id)
			{
				value[valueid] = null
				constraint_changed = true
			}
			if (value_default[valueid] = other.id)
			{
				value_default[valueid] = null
				constraint_changed = true
			}
		}
		if (constraint_changed)
		{
			update_matrix = true
			keyframe_value_cache_valid = false
		}

		if (value[e_value.TEXTURE_OBJ] = other.id)
			value[e_value.TEXTURE_OBJ] = null
			
		if (value[e_value.TEXTURE_MATERIAL_OBJ] = other.id)
			value[e_value.TEXTURE_MATERIAL_OBJ] = null
			
		if (value[e_value.TEXTURE_NORMAL_OBJ] = other.id)
			value[e_value.TEXTURE_NORMAL_OBJ] = null
			
		if (value[e_value.PATH_OBJ] = other.id)
			value[e_value.PATH_OBJ] = null
			
		if (value[e_value.IK_TARGET] = other.id)
			value[e_value.IK_TARGET] = null
			
		if (value[e_value.IK_TARGET_ANGLE] = other.id)
			value[e_value.IK_TARGET_ANGLE] = null
			
		if (value[e_value.ATTRACTOR] = other.id)
			value[e_value.ATTRACTOR] = null
			
		if (value_inherit[e_value.PATH_OBJ] = other.id)
			update_matrix = true
			
		if (value[e_value.IK_TARGET] = other.id)
			update_matrix = true
			
		if (value[e_value.IK_TARGET_ANGLE] = other.id)
			update_matrix = true
			
		if (value_inherit[e_value.ATTRACTOR] = other.id)
			update_matrix = true
			
		if (value_inherit[e_value.TEXTURE_OBJ] = other.id) 
			update_matrix = true
			
		if (value_inherit[e_value.TEXTURE_MATERIAL_OBJ] = other.id) 
			update_matrix = true
			
		if (value_inherit[e_value.TEXTURE_NORMAL_OBJ] = other.id) 
			update_matrix = true
	}
		
	with (obj_keyframe)
	{
		var constraint_target_values = [ e_value.POS_TARGET, e_value.ROT_TARGET, e_value.SCALE_TARGET, e_value.COPY_BEND_TARGET ];
		var constraint_changed = false;
		for (var i = 0; i < array_length(constraint_target_values); i++)
		{
			var valueid = constraint_target_values[i];
			if (value[valueid] = other.id)
			{
				value[valueid] = null
				constraint_changed = true
			}
		}
		if (constraint_changed)
		{
			timeline.update_matrix = true
			timeline.keyframe_value_cache_valid = false
		}

		if (value[e_value.PATH_OBJ] = other.id)
			value[e_value.PATH_OBJ] = null
			
		if (value[e_value.IK_TARGET] = other.id)
			value[e_value.IK_TARGET] = null
			
		if (value[e_value.IK_TARGET_ANGLE] = other.id)
			value[e_value.IK_TARGET_ANGLE] = null
			
		if (value[e_value.ATTRACTOR] = other.id)
			value[e_value.ATTRACTOR] = null
			
		if (value[e_value.TEXTURE_OBJ] = other.id)
			value[e_value.TEXTURE_OBJ] = null
			
		if (value[e_value.TEXTURE_MATERIAL_OBJ] = other.id)
			value[e_value.TEXTURE_MATERIAL_OBJ] = null
			
		if (value[e_value.TEXTURE_NORMAL_OBJ] = other.id)
			value[e_value.TEXTURE_NORMAL_OBJ] = null
	}
		
	if (app.timeline_camera = id)
		app.timeline_camera = null
	
	tl_camera_effects_reset()
	
	if (type = e_tl_type.CAMERA_EFFECT)
	{
		for (var c = 0; c < ds_list_size(camera_effect_name_list); c++)
			ds_map_delete(collapse_map, camera_effect_name_list[|c] + save_id)
		
		ds_map_delete(collapse_map, "dof_bokeh" + save_id)
		ds_map_delete(collapse_map, "dof_fringe" + save_id)
	}
		
	while (ds_list_size(keyframe_list))
		with (keyframe_list[|0])
			instance_destroy()
		
	ds_list_destroy(keyframe_list)
		
	with (obj_particle)
		if (creator = other.id)
			instance_destroy()
		
	if (particle_list)
		ds_list_destroy(particle_list)
		
	if (!has_temp)
	{
		if (type = e_tl_type.EQUIPMENT || type = e_tl_type.SPECIAL_BLOCK)
		{
			if (model_texture_name_map != null)	
				ds_map_destroy(model_texture_name_map)
				
			if (model_texture_material_name_map != null)	
				ds_map_destroy(model_texture_material_name_map)
				
			if (model_texture_normal_name_map != null)	
				ds_map_destroy(model_texture_normal_name_map)

			if (model_shape_texture_name_map != null)
				ds_map_destroy(model_shape_texture_name_map)

			if (model_shape_texture_material_name_map != null)
				ds_map_destroy(model_shape_texture_material_name_map)

			if (model_shape_texture_normal_name_map != null)
				ds_map_destroy(model_shape_texture_normal_name_map)
				
			if (model_hide_list != null)
				ds_list_destroy(model_hide_list)

			if (model_shape_hide_list != null)
				ds_list_destroy(model_shape_hide_list)
				
			if (model_color_name_map != null)	
				ds_map_destroy(model_color_name_map)
				
			if (model_color_map != null)	
				ds_map_destroy(model_color_map)

			if (sprite_exists(pattern_skin))
				texture_free(pattern_skin)
		}
		else if (type = e_tl_type.BLOCK)
			block_meshes_destroy()
	}
		
	// Clear edited scenery
	for (var s = 0; s < array_length(block_meshes_edit); s++)
		if (block_meshes_edit[s] != null)
			with (block_meshes_edit[s])
				instance_destroy()
	
	block_meshes_edit = []
	
	blocks_added_palette = []
	blocks_added = []

	tl_update_block_build(true)
	
	if (model_shape_vbuffer_map != null)
	{
		var key = ds_map_find_first(model_shape_vbuffer_map);
		while (!is_undefined(key))
		{
			if (instance_exists(key) && key.vbuffer_default != model_shape_vbuffer_map[?key]) // Don't clear default buffers
				vbuffer_destroy(model_shape_vbuffer_map[?key])
				
			key = ds_map_find_next(model_shape_vbuffer_map, key)
		}
		ds_map_destroy(model_shape_vbuffer_map)
	}
		
	if (model_shape_alpha_map != null)
		ds_map_destroy(model_shape_alpha_map)
		
	if (surface_exists(cam_surf))
		surface_free(cam_surf)
		
	if (surface_exists(cam_surf_tmp))
		surface_free(cam_surf_tmp)
		
	delete_ready = true
}
