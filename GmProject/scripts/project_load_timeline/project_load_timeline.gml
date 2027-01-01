function project_load_timeline(map)
{
	if (!ds_map_valid(map))
		return 0
	
	with (new_obj(obj_timeline))
	{
		loaded = true
		load_id = value_get_string(map[?"id"], save_id)
		save_id_map[?load_id] = load_id
		
		var typename = value_get_string(map[?"type"]);
		if (ds_map_exists(legacy_type_name_map, typename))
			typename = legacy_type_name_map[?typename]
		
		type = ds_list_find_index(tl_type_name_list, typename)
		name = value_get_string(map[?"name"], name)
		
		temp = value_get_save_id(map[?"temp"], temp)
		has_temp = value_get_real(map[?"has_temp"], type < e_temp_type.amount)
		animated = value_get_real(map[?"animated"], animated)
		
		if (type = e_tl_type.AUDIO_TRACK)
			animated = true
		
		color_tag = value_get_real(map[?"color_tag"], color_tag)
		hide = value_get_real(map[?"hide"], hide)
		lock = value_get_real(map[?"lock"], lock)
		ghost = value_get_real(map[?"ghost"], ghost)
		
		if (load_format >= e_project.FORMAT_210)
		{
			render_depth = value_get_real(map[?"render_depth"], render_depth)
			render_depth_custom = value_get_real(map[?"render_depth_custom"], render_depth_custom)
		}
		else
			render_depth = value_get_real(map[?"depth"], render_depth)
		
		if (type = e_tl_type.MODEL_PART)
			model_part_name = value_get_string(map[?"model_part_name"], model_part_name)
		
		else if (type = e_tl_type.TEXT)
		{
			if (load_format < e_project.FORMAT_210)
			{
				value_default[e_value.TEXT_OUTLINE_COLOR] = c_white
				value[e_value.TEXT_OUTLINE_COLOR] = c_white
			}
			value_default[e_value.TEXT] = value_get_string(map[?"text"], value_default[e_value.TEXT])
			text_aa = value_get_real(map[?"text_aa"], text_aa)
		}
		
		else if (type = e_tl_type.CAMERA_EFFECT)
			camera_effect_type = value_get_real(map[?"camera_effect_type"], e_cam_fx.FADE)
		
		part_of = value_get_save_id(map[?"part_of"], part_of)
		
		block_build_name = value_get_string(map[?"block_build_name"], "")
		block_build_state = value_get_state_vars(map[?"block_build_state"])
		
		if (block_build_name != "")
		{
			var builddata = block_get_name_state(block_build_name, block_build_state);
			block_build_name = builddata[0]
			block_build_state = builddata[1]
		}
		
		if (((type = e_tl_type.EQUIPMENT || type = e_tl_type.SPECIAL_BLOCK) && part_of != null) ||
			(type = e_tl_type.SPECIAL_BLOCK && !has_temp))
		{
			if (part_of = null && !has_temp)
			{
				model_tex = value_get_save_id(map[?"model_tex"], project_pack_res)
				model_tex_material = value_get_save_id(map[?"model_tex_material"], project_pack_res)
				model_tex_normal = value_get_save_id(map[?"model_tex_normal"], project_pack_res)
				model_use_blend_color = value_get_real(map[?"model_use_blend_color"], false)
				model_blend_color = value_get_color(map[?"model_blend_color"], c_white)
				model_blend_color_default = model_blend_color
			}

			var modelmap = map[?"model"];
			if (ds_map_valid(modelmap))
			{
				model_name = value_get_string(modelmap[?"name"], "")
				model_state = value_get_state_vars(modelmap[?"state"])
			}

			if (part_of != null)
				part_root = value_get_save_id(map[?"part_root"], part_root)

			// Pattern values
			pattern_type = value_get_string(map[?"pattern_type"], pattern_type)

			// Legacy "is_banner" value
			if (load_format < e_project.FORMAT_200_PRE_5)
			{
				var isbanner = value_get_real(map[?"is_banner"], false);
				
				if (isbanner)
					pattern_type = "banner"
			}

			if (pattern_type != "")
			{
				var basecolor, patternlist, colorlist;
				
				if (load_format < e_project.FORMAT_200_PRE_5)
				{
					basecolor = value_get_string(map[?"banner_base_color"], "white")
					patternlist = map[?"banner_pattern_list"]
					colorlist = map[?"banner_color_list"]
				}
				else
				{
					basecolor = value_get_string(map[?"pattern_base_color"], "white")
					patternlist = map[?"pattern_pattern_list"]
					colorlist = map[?"pattern_color_list"]
				}

				pattern_base_color = minecraft_swatch_dyes.map[?basecolor]

				if (ds_list_valid(patternlist))
				{
					pattern_pattern_list = []
					for (var p = 0; p < ds_list_size(patternlist); p++)
						array_add(pattern_pattern_list, patternlist[|p])
				}
				
				if (ds_list_valid(colorlist))
				{
					pattern_color_list = []
					for (var c = 0; c < ds_list_size(colorlist); c++)
						array_add(pattern_color_list, minecraft_swatch_dyes.map[? colorlist[|c]])
				}
			}
		}
		
		// Block part
		else if (part_of != null && type = e_tl_type.BLOCK)
		{
			var blockmap = map[?"block"];
			if (ds_map_valid(blockmap))
			{
				if (load_format < e_project.FORMAT_120_PRE_1)
				{
					// Read legacy block
					var bid = value_get_real(blockmap[?"legacy_id"], 2);
					var bdata = value_get_real(blockmap[?"legacy_data"], 0);
					if (legacy_block_set[bid])
					{
						var block = legacy_block_obj[bid, bdata];
						if (block != null)
						{
							block_name = block.name
							block_state = block_get_state_id_state_vars(block, legacy_block_state_id[bid, bdata])
						}
					}
				}
				else
				{
					block_name = value_get_string(blockmap[?"name"], "")
					block_state = value_get_state_vars(blockmap[?"state"])
				}
			}
		}
		
		// Block without template
		else if (type = e_tl_type.BLOCK && !has_temp)
		{
			var directblockmap = map[?"block"];
			if (ds_map_valid(directblockmap))
			{
				block_name = value_get_string(directblockmap[?"name"], "")
				block_state = value_get_state_vars(directblockmap[?"state"])
				block_tex = value_get_save_id(directblockmap[?"tex"], project_pack_res)
				block_tex_material = value_get_save_id(directblockmap[?"tex_material"], project_pack_res)
				block_tex_normal = value_get_save_id(directblockmap[?"tex_normal"], project_pack_res)
				block_randomize = value_get_real(directblockmap[?"randomize"], true)
				block_transform = value_get_real(directblockmap[?"transform"], block_transform)
				block_repeat_enable = value_get_real(directblockmap[?"repeat_enable"], false)
				block_repeat = value_get_point3D(directblockmap[?"repeat"], vec3(1))
				block_center_legacy = false
				block_center = value_get_real(directblockmap[?"center"], false)
			}
		}
		
		// Text
		else if (type = e_tl_type.TEXT && !has_temp && part_of = null)
		{
			text_font = value_get_save_id(map[?"text_font"], project_pack_res)
			text_3d = value_get_real(map[?"text_3d"], false)
			text_face_camera = value_get_real(map[?"text_face_camera"], false)
		}

		if (type = e_tl_type.STRUCTURE)
		{
			block_tex = value_get_save_id(map[?"block_tex"], project_pack_res)
			block_tex_material = value_get_save_id(map[?"block_tex_material"], project_pack_res)
			block_tex_normal = value_get_save_id(map[?"block_tex_normal"], project_pack_res)
		}

		// Map legacy block
		if (type = e_tl_type.BLOCK && (part_of != null || !has_temp))
		{
			var blockdata = block_get_name_state(block_name, block_state);
			block_name = blockdata[0]
			block_state = blockdata[1]
		}

		// Added blocks to structures and scenery
		if (type_is_structure(type))
		{
			var palette, blocks;
			palette = map[?"blocks_added_palette"]
			blocks = map[?"blocks_added"]

			if (ds_list_valid(palette) && ds_list_valid(blocks))
			{
				blocks_added_palette = []
				blocks_added = []

				for (var i = 0; i < ds_list_size(palette); i++)
				{
					var entry, block, vars, stateid;
					entry = palette[|i]
					block = null
					vars = []
					stateid = 0

					if (ds_list_valid(entry) && ds_list_size(entry) > 0)
					{
						for (var s = 1; s < ds_list_size(entry); s++)
						{
							if (!is_string(entry[|s]))
								continue

							var prop = string_get_state_vars(entry[|s]);
							if (is_array(prop))
								state_vars_add(vars, prop)
						}

						// Map legacy block
						var blockdata = block_get_name_state(entry[|0], vars);
						block = mc_assets.block_name_map[?blockdata[0]]
						vars = blockdata[1]
					}

					if (is_undefined(block))
						block = null

					if (block != null)
						stateid = block_get_state_id(block, vars)

					array_add(blocks_added_palette, [ block != null ? block.block_id : 0, stateid, state_vars_get_value(vars, "waterlogged") = "true" ], false)
				}

				for (var i = 0; i < ds_list_size(blocks); i++)
				{
					var entry = blocks[|i];
					if (!ds_list_valid(entry) || ds_list_size(entry) != 2)
						continue

					var pos, index;
					pos = value_get_point3D(entry[|0])
					index = value_get_real(entry[|1], -1)
					
					if (pos != null && index >= 0 && index < array_length(blocks_added_palette) && index = floor(index))
						array_add(blocks_added, [ pos, index ], false)
				}
			}
		}
		
		var partslist = map[?"parts"];
		if (ds_list_valid(partslist))
		{
			part_list = ds_list_create()
			for (var p = 0; p < ds_list_size(partslist); p++)
				ds_list_add(part_list, partslist[|p])
		}
		
		// Default values
		if (type = e_tl_type.ENVIRONMENT && load_format < e_project.FORMAT_210)
		{
			value_default[e_value.ENV_SKY_TIME] = -45
			value_default[e_value.ENV_SKY_ROTATION] = 0
			value_default[e_value.ENV_SKY_CLOUDS_OFFSET_Z] = 1024
		}

		var defaultmap = map[?"default_values"];
		project_load_values(defaultmap, value_default)
		project_load_values_update_default(defaultmap, value_default)
		
		if (!animated)
		{
			value = array_copy_1d(value_default)
			var currentmap = map[?"current_values"];
			if (ds_map_valid(currentmap))
				project_load_values(currentmap, value)
		}
		
		if (load_format < e_project.FORMAT_210 && type = e_tl_type.CAMERA)
		{
			legacy_camera_effect_default = array_create(e_cam_fx.amount, false)
			legacy_camera_effect_available = array_create(e_cam_fx.amount, false)
			legacy_camera_effect_default[e_cam_fx.FADE] = (value_default[e_value.ALPHA] < 1 || value_default[e_value.MIX_PERCENT] > 0)
			
			for (var fx = e_cam_fx.SHAKE; fx < ds_list_size(camera_effect_legacy_name_list); fx++)
				if (ds_map_valid(defaultmap))
					legacy_camera_effect_default[fx] = value_get_real(defaultmap[?camera_effect_legacy_name_list[|fx]], false)
			
			for (var fx = 0; fx < ds_list_size(camera_effect_legacy_name_list); fx++)
				legacy_camera_effect_available[fx] = legacy_camera_effect_default[fx]
		}
		
		// Preserve anti-aliasing from legacy frame values
		if (type = e_tl_type.TEXT && ds_map_valid(defaultmap))
			text_aa = text_aa || value_get_real(defaultmap[?"TEXT_AA"], false)
		
		// Keyframes
		var kfmap, texttemplatesettings;
		kfmap = map[?"keyframes"]
		texttemplatesettings = value_get_real(map[?"text_template_settings"], false)
		
		if (ds_map_valid(kfmap))
		{
			var key = ds_map_find_first(kfmap);
			keyframe_array = 0
			while (!is_undefined(key))
			{
				var framemap = kfmap[?key];
				
				if (type = e_tl_type.TEXT && ds_map_valid(framemap))
					text_aa = text_aa || value_get_real(framemap[?"TEXT_AA"], false)
					
				with (new_obj(obj_keyframe))
				{
					position = string_get_real(key)
					loaded = true
					timeline = other.id
					selected = false
					sound_play_index = null
					
					for (var v = 0; v < e_value.amount; v++)
						value[v] = other.value_default[v]
					
					project_load_values(kfmap[?key], value)
					project_load_values_update(kfmap[?key])
					
					if (load_format < e_project.FORMAT_210 && other.type = e_tl_type.CAMERA)
					{
						legacy_camera_effect_enabled = array_create(e_cam_fx.amount, false)
						legacy_camera_effect_enabled[e_cam_fx.FADE] = (value[e_value.ALPHA] < 1 || value[e_value.MIX_PERCENT] > 0)
						
						for (var fx = e_cam_fx.SHAKE; fx < ds_list_size(camera_effect_legacy_name_list); fx++)
							legacy_camera_effect_enabled[fx] = value_get_real(framemap[?camera_effect_legacy_name_list[|fx]], other.legacy_camera_effect_default[fx])
						
						for (var fx = 0; fx < ds_list_size(camera_effect_legacy_name_list); fx++)
							if (legacy_camera_effect_enabled[fx])
								other.legacy_camera_effect_available[fx] = true
					}
					
					if (other.type = e_tl_type.TEXT && other.has_temp && !texttemplatesettings)
					{
						value[e_value.TEXT_CUSTOM_ALIGNMENT] = true
						value[e_value.TEXT_CUSTOM_OUTLINE] = true
					}
					
					other.keyframe_array[position] = id
				}
				key = ds_map_find_next(kfmap, key)
			}
			
			// Create list (in the same order as position)
			for (var i = 0; i < array_length(keyframe_array); i++)
				if (keyframe_array[i] > 0)
					ds_list_add(keyframe_list, keyframe_array[i])
		}
		
		// Convert sky and cloud defaults after legacy keyframes have inherited them
		if (type = e_tl_type.ENVIRONMENT && load_format < e_project.FORMAT_210)
		{
			value_default[e_value.ENV_SKY_TIME] *= -1
			value_default[e_value.ENV_SKY_CLOUDS_SPEED] *= -1
			value_default[e_value.ENV_SKY_CLOUDS_OFFSET_Y] *= -1

			if (!animated)
			{
				value[e_value.ENV_SKY_TIME] *= -1
				value[e_value.ENV_SKY_CLOUDS_SPEED] *= -1
				value[e_value.ENV_SKY_CLOUDS_OFFSET_Y] *= -1
			}
		}

		if (type = e_tl_type.TEXT && has_temp && !texttemplatesettings)
		{
			value_default[e_value.TEXT_CUSTOM_ALIGNMENT] = true
			value_default[e_value.TEXT_CUSTOM_OUTLINE] = true
		}
		
		parent = value_get_save_id(map[?"parent"], parent)
		parent_tree_index = value_get_real(map[?"parent_tree_index"], null)
		
		lock_bend = value_get_real(map[?"lock_bend"], lock_bend)
		tree_extend = value_get_real(map[?"tree_extend"], tree_extend)
		
		var inheritmap = map[?"inherit"];
		if (ds_map_valid(inheritmap))
		{
			inherit_position = value_get_real(inheritmap[?"position"], inherit_position)
			inherit_rotation = value_get_real(inheritmap[?"rotation"], inherit_rotation)
			inherit_rot_point = value_get_real(inheritmap[?"rot_point"], inherit_rot_point)
			inherit_scale = value_get_real(inheritmap[?"scale"], inherit_scale)
			inherit_alpha = value_get_real(inheritmap[?"alpha"], inherit_alpha)
			inherit_color = value_get_real(inheritmap[?"color"], inherit_color)
			inherit_visibility = value_get_real(inheritmap[?"visibility"], inherit_visibility)
			inherit_bend = value_get_real(inheritmap[?"bend"], inherit_bend)
			inherit_texture = value_get_real(inheritmap[?"texture"], inherit_texture)
			inherit_surface = value_get_real(inheritmap[?"surface"], inherit_surface)
			inherit_subsurface = value_get_real(inheritmap[?"subsurface"], inherit_subsurface)
			inherit_glow_color = value_get_real(inheritmap[?"glow_color"], inherit_glow_color)
			inherit_select = value_get_real(inheritmap[?"select"], inherit_select)
			inherit_pose = value_get_real(inheritmap[?"pose"], inherit_pose)
		}
		
		rot_point_custom = value_get_real(map[?"rot_point_custom"], rot_point_custom)
		rot_point = value_get_point3D(map[?"rot_point"], rot_point)
		
		backfaces = value_get_real(map[?"backfaces"], backfaces)
		texture_blur = value_get_real(map[?"texture_blur"], texture_blur)
		texture_filtering = value_get_real(map[?"texture_filtering"], texture_filtering)
		shadows = value_get_real(map[?"shadows"], shadows)
		realistic_falloff = value_get_real(map[?"realistic_falloff"], realistic_falloff)
		ssao = value_get_real(map[?"ssao"], ssao)
		glow = value_get_real(map[?"glow"], glow)
		glow_texture = value_get_real(map[?"glow_texture"], glow_texture)
		only_render_glow = value_get_real(map[?"only_render_glow"], only_render_glow)
		glint_mode = value_get_real(map[?"glint_mode"], e_glint.NONE)
		glint_enabled = value_get_real(map[?"glint_enabled"], glint_mode != e_glint.NONE)
		glint_scale = value_get_real(map[?"glint_scale"], glint_scale)
		glint_speed = value_get_real(map[?"glint_speed"], glint_speed)
		glint_strength = value_get_real(map[?"glint_strength"], glint_strength)
		
		glint_tex = value_get_save_id(map[?"glint_tex"], project_pack_res)
		
		fog = value_get_real(map[?"fog"], fog)
		
		if (type_has_wind(type))
		{
			wind = value_get_real(map[?"wind"], wind)
			wind_terrain = value_get_real(map[?"wind_terrain"], wind_terrain)
		}
		
		var modevisible = map[?"mode_visible"];
		if (ds_list_valid(modevisible))
		{
			for (var i = 0; i < min(ds_list_size(modevisible), e_renderer.COMMON); i++)
				mode_visible[i] = value_get_real(modevisible[|i], mode_visible[i])
		}
		else
		{
			// Convert legacy quality hiding flags to renderer visibility
			mode_visible[e_renderer.QUICK] = !value_get_real(map[?"lq_hiding"], false)
			mode_visible[e_renderer.STANDARD] = mode_visible[e_renderer.QUICK]
			mode_visible[e_renderer.REALISTIC] = !value_get_real(map[?"hq_hiding"], false)
		}

		blend_mode = value_get_string(map[?"blend_mode"], blend_mode)
		
		if (load_format < e_project.FORMAT_200_PRE_5)
			alpha_mode = e_alpha_mode.BLEND
		else
			alpha_mode = value_get_real(map[?"alpha_mode"], alpha_mode)

		scale_resize = value_get_real(map[?"scale_resize"], scale_resize)
		
		var pathmap = map[?"path"];
		if (ds_map_valid(pathmap))
		{
			path_closed = value_get_real(pathmap[?"closed"], path_closed)
			path_smooth = value_get_real(pathmap[?"smooth"], path_smooth)
			path_detail = value_get_real(pathmap[?"detail"], path_detail)
			path_shape = value_get_string(pathmap[?"shape"], path_shape)
			path_shape_radius = value_get_real(pathmap[?"shape_radius"], path_shape_radius)
			path_shape_invert = value_get_real(pathmap[?"shape_invert"], path_shape_invert)
			path_shape_smooth_segments = value_get_real(pathmap[?"shape_smooth_segments"], path_shape_smooth_segments)
			path_shape_smooth_ring = value_get_real(pathmap[?"shape_smooth_ring"], path_shape_smooth_ring)
			path_shape_detail = value_get_real(pathmap[?"shape_detail"], path_shape_detail)
			path_shape_tex_mapped = value_get_real(pathmap[?"shape_tex_mapped"], path_shape_tex_mapped)
			path_shape_tex_length = value_get_real(pathmap[?"shape_tex_length"], path_shape_tex_length)
			
			if (load_format < e_project.FORMAT_CTB_106)
			{
				path_shape_tex_mapped = true
				
				if (!value_get_real(pathmap[?"shape_generate"], false))
				{
					path_shape = "none"
					path_shape_tex_mapped = false
				}
				else if (value_get_real(pathmap[?"shape_tube"], false))
					path_shape = "tube"
				else
					path_shape = "flat"
			}
		}
	}
}
