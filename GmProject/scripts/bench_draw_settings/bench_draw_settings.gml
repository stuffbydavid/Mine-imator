/// @arg x
/// @arg y
/// @arg width
/// @arg minimumheight
/// @arg maximumheight

function bench_draw_settings(bx, by, bw, minhei, maxhei)
{
	dx = bx
	dy = by
	dw = bw
	content_x = dx
	content_y = dy
	content_width = dw
	content_height = dh
	
	var prevalpha, aniease, startdy, footerh;
	prevalpha = draw_get_alpha()
	
	bench_settings_ani += test_reduced_motion(1, (0.09 * delta))
	bench_settings_ani = clamp(bench_settings_ani, 0, 1)
	
	aniease = ease("easeoutcirc", bench_settings_ani)
	draw_set_alpha(aniease * prevalpha)
	
	dx += -16 + (16 * aniease)
	
	startdy = dy
	
	// Preview
	if (array_contains(bench_tab_preview, bench_tab))
	{
		preview_draw(bench_settings.preview, dx, dy, dw, bench_header_height)
		dy += bench_header_height + 8
	}
	
	// Example image
	if (array_contains(bench_tab_example, bench_tab))
	{
		var subimg = 0;
		switch (bench_tab)
		{
			case e_bench_tab.WORLD:				subimg = e_bench_example.WORLD; break
			case e_bench_tab.CAMERA:			subimg = e_bench_example.CAMERA; break
			case e_bench_tab.AUDIO_TRACK:		subimg = e_bench_example.AUDIO_TRACK; break
			case e_bench_tab.CAMERA_EFFECT:
				subimg = e_bench_example.CAMERA_EFFECT
				if (bench_settings.camera_effect_show)
					subimg += 1 + bench_settings.camera_effect_type
				break
			case e_bench_tab.LIGHT_SOURCE:		subimg = (bench_settings.light_type = e_tl_type.POINT_LIGHT) ? e_bench_example.POINT_LIGHT : e_bench_example.SPOT_LIGHT; break
			case e_bench_tab.PATH:				subimg = e_bench_example.PATH; break
			case e_bench_tab.ENVIRONMENT:		subimg = e_bench_example.ENVIRONMENT; break
		}
		
		var sprwid = sprite_get_width(spr_bench_example);
		if (dw < sprwid)
		{
			var maxwid = max(0, dw);
			draw_sprite_part(spr_bench_example, subimg, (sprwid - maxwid) / 2, 0, maxwid, sprite_get_height(spr_bench_example), dx, dy)
		}
		else
			draw_sprite(spr_bench_example, subimg, floor(dx + (dw - sprwid) / 2), dy)
		
		dy += bench_header_height + 16
	}

	menu_bench = true
	
	bench_buttons_hidden = false
	bench_buttons_bottom = true
	
	bench_create_disabled = false
	bench_create_name = "bench/create"
	bench_create_icon = icons.ASSET_ADD
	bench_create_button = e_bench_button.CREATE
	
	bench_edit_hidden = true
	bench_edit_name = "bench/edit"
	bench_edit_icon = icons.PENCIL
	bench_edit_button = e_bench_button.EDIT
	bench_edit_script = null
	bench_edit_active = false

	// Size lists without carrying over the previous tab's minimum height
	bench_height_min = min(minhei, maxhei)
	bench_height_goal = clamp(bench_height_custom, bench_height_min, maxhei)
	bench_list_height = 0
	bench_list_height_min = 0
	bench_settings_height_min = ui_large_height * (setting_advanced_mode ? 4 : 3)
	
	switch (bench_tab)
	{
		case e_bench_tab.PROJECT:			bench_draw_settings_project(); break
		case e_bench_tab.CHARACTER:
		case e_bench_tab.EQUIPMENT:
		case e_bench_tab.SPECIAL_BLOCK:
		case e_bench_tab.MODEL_PART:		bench_draw_settings_character(); break
		case e_bench_tab.MODEL:				bench_draw_settings_model(); break
		case e_bench_tab.ITEM:				bench_draw_settings_item(); break
		case e_bench_tab.WORLD:				bench_draw_settings_world(); break
		case e_bench_tab.SCHEMATIC:			bench_draw_settings_schematic(); break
		case e_bench_tab.BLOCK:				bench_draw_settings_block(); break
		case e_bench_tab.CAMERA:			bench_draw_settings_camera(); break
		case e_bench_tab.SOUND:				bench_draw_settings_sound(); break
		case e_bench_tab.AUDIO_TRACK:		bench_draw_settings_audio_track(); break
		case e_bench_tab.PARTICLE_SPAWNER:	bench_draw_settings_particle_spawner(); break
		case e_bench_tab.TEXT:				bench_draw_settings_text(); break
		case e_bench_tab.CAMERA_EFFECT:		bench_draw_settings_camera_effects(); break
		case e_bench_tab.LIGHT_SOURCE:		bench_draw_settings_light_source(); break
		case e_bench_tab.PATH:				bench_draw_settings_path(); break
		case e_bench_tab.ENVIRONMENT:		bench_draw_settings_environment(); break
		case e_bench_tab.SHAPE:				bench_draw_settings_shape(); break
	}

	if (!bench_buttons_hidden && !bench_buttons_bottom)
		dy += ui_large_height

	footerh = (bench_buttons_hidden && (bench_tab != e_bench_tab.PROJECT || !bench_create_disabled)) ? 24 : bench_footer_height + 8
	bench_height_min = clamp(dy - by + footerh - max(0, bench_list_height - bench_list_height_min), bench_height_min, maxhei)
	bench_height_goal = max(bench_height_goal, bench_height_min)

	menu_bench = false
	
	draw_set_alpha(prevalpha)
	
	dx = bx
	
	if (bench_buttons_hidden)
		return 0

	var wid, buttonx, buttony;
	wid = button_label_width(bench_create_name, bench_create_icon, 56)
	buttonx = dx + (dw - wid) / 2
	
	if (bench_buttons_bottom)
		buttony = startdy + min(dh, bench_height_goal) - bench_footer_height
	else
		buttony = dy

	// Edit
	if (!bench_edit_hidden)
	{
		wid = dw / 2 - 4
		buttonx = dx + wid + 8

		if (draw_button_label(bench_edit_name, dx, buttony, wid, bench_edit_icon, e_button.NORMAL_BIG, null, e_anchor.LEFT, bench_create_disabled))
		{
			if (bench_edit_script != null)
				script_execute(bench_edit_script, bench_settings)
			else
			{
				action_bench_create(bench_edit_button)
				bench_show_ani_type = "hide"
			}
		}

		if (bench_edit_active)
			current_microani.active.value = true
	}
	
	// Create
	if (draw_button_label(bench_create_name, buttonx, buttony, wid, bench_create_icon, e_button.FILLED_BIG, null, e_anchor.LEFT, bench_create_disabled))
	{
		action_bench_create(bench_create_button)
		bench_show_ani_type = "hide"
	}
}
