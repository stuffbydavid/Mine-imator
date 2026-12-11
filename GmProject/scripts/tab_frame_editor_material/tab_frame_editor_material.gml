function tab_frame_editor_material()
{
	// Texture
	tab_frame_editor_texture()
	
	// Opacity
	tab_control_meter()
	draw_meter("frame_editor/opacity", dx, dy, dw, round(tl_edit.value[e_value.ALPHA] * 100), 0, 100, 100, 1, tab.material.tbx_alpha, action_tl_frame_alpha, "frame_editor/opacity_tip")
	tab_next()
	
	// Emissive
	if (tl_edit.value_type[e_value_type.MATERIAL_SURFACE])
	{
		tab_control_dragger()
		draw_dragger("frame_editor/emissive", dx, dy, dragger_width, round(tl_edit.value[e_value.EMISSIVE] * 100), .1, 0, no_limit, 0, 1, tab.material.tbx_emissive, action_tl_frame_emissive, null, true, false, "frame_editor/emissive_tip")
		tab_next()
	}

	// Color properties
	if (tl_edit.value_type[e_value_type.MATERIAL_COLOR])
		tab_frame_editor_color(tab.material.tbx_mix_percent)
	
	// Only show more settings in 'Advanced mode'
	if (!setting_advanced_mode)
		return 0
	
	// Surface properties
	if (tl_edit.value_type[e_value_type.MATERIAL_SURFACE])
	{
		tab_control_switch()
		draw_button_collapse("frame_editor/material_surface", collapse_map[?"frame_editor/material_surface"], null, true, "frame_editor/surface")
		tab_next()
	
		if (collapse_map[?"frame_editor/material_surface"])
		{
			tab_collapse_start()
		
			// Material texture
			tab_frame_editor_texture_material()
		
			// Normal texture
			if (project_render_material_maps)
				tab_frame_editor_texture_normal()
		
			tab_collapse_end()
		}
	}
	
	// Subsurface properties
	if (tl_edit.value_type[e_value_type.MATERIAL_SUBSURFACE])
	{
		tab_control_switch()
		draw_button_collapse("frame_editor/material_subsurface", collapse_map[?"frame_editor/material_subsurface"], null, true, "frame_editor/subsurface")
		tab_next()
	
		if (collapse_map[?"frame_editor/material_subsurface"])
		{
			tab_collapse_start()
			
			// Subsurface radius
			tab_control_dragger()
			draw_dragger("frame_editor/subsurface/radius", dx, dy, dragger_width, tl_edit.value[e_value.SUBSURFACE], .1, 0, no_limit, 0, 0.01, tab.material.tbx_subsurface, action_tl_frame_subsurface)
			tab_next()
			
			// Subsurface RGB radius
			textfield_group_add("frame_editor/subsurface/radius/red", round(tl_edit.value[e_value.SUBSURFACE_RADIUS_RED] * 100), 100, action_tl_frame_subsurface_red, X, tab.material.tbx_subsurface_radius[X])
			textfield_group_add("frame_editor/subsurface/radius/green", round(tl_edit.value[e_value.SUBSURFACE_RADIUS_GREEN] * 100), 100, action_tl_frame_subsurface_green, X, tab.material.tbx_subsurface_radius[Y])
			textfield_group_add("frame_editor/subsurface/radius/blue", round(tl_edit.value[e_value.SUBSURFACE_RADIUS_BLUE] * 100), 100, action_tl_frame_subsurface_blue, X, tab.material.tbx_subsurface_radius[Z])
			
			tab_control_textfield_group()
			draw_textfield_group("frame_editor/subsurface/radius/rgb", dx, dy, dw, 1, 0, 100, .1, false, true, 3)
			tab_next()
	
			// Subsurface color
			tab_control_color()
			draw_button_color("frame_editor/subsurface/color", dx, dy, dw, tl_edit.value[e_value.SUBSURFACE_COLOR], c_white, false, action_tl_frame_subsurface_color)
			tab_next()
		
			tab_collapse_end()
		}
	}
	
	// Wind influence
	if (type_has_wind(tl_edit.type) && (tl_edit.wind || tl_edit.wind_terrain))
	{
		tab_control_meter()
		draw_meter("frame_editor/wind_influence", dx, dy, dw, round(tl_edit.value[e_value.WIND_INFLUENCE] * 100), 0, 100, 100, 1, tab.material.tbx_wind_influence, action_tl_frame_wind_influence)
		tab_next()
	}
}
