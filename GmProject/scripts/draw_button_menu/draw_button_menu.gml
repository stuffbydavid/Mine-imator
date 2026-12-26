/// @arg name
/// @arg type
/// @arg x
/// @arg y
/// @arg width
/// @arg height
/// @arg value
/// @arg text
/// @arg script
/// @arg [disabled]
/// @arg [texture]
/// @arg [icon]
/// @arg [caption]
/// @arg [texcolor]
/// @arg [texalpha]
/// @arg [captionwidth]
/// @arg [tip]

function draw_button_menu(name, type, xx, yy, wid, hei, value, text, script, disabled = false, tex = null, icon = null, caption = "", texcolor = null, texalpha = null, capwid = null, tip = "")
{
	if (texcolor = null)
		texcolor = c_white
	
	if (texalpha = null)
		texalpha = 1
		
	var flip, mouseon, cap, menuactive, menuhide, menuid, nameid, showsearch, clipitem;
	
	// Caption
	if (menu_model_current != null)
	{
		cap = minecraft_asset_get_name("model/state", name)
		name = "model/state/" + name
	}
	else if (menu_block_current != null)
	{
		cap = minecraft_asset_get_name("block/state", name)
		name = "block/state/" + name
	}
	else
		cap = text_get(name)
	
	if (menu_bench)
		nameid = "bench" + name
	else if (content_tab = null && popup_current != null)
		nameid = popup_current.name + name
	else
		nameid = name
	
	if (camera_effect_type_edit != null)
		nameid += "fx" + string(camera_effect_type_edit)

	// Check if menu is currently active
	menuactive = false
	menuhide = false
	menuid = null
	
	for (var i = 0; i < ds_list_size(menu_list); i++)
	{
		if (menu_list[|i].menu_name = nameid)
		{
			menuactive = true
			menuhide = menu_list[|i].menu_ani_type = "hide"
			menuid = menu_list[|i]
		}
	}
	
	showsearch = (type != e_menu.TRANSITION_LIST && menuactive && !menuhide)
	
	flip = (yy + hei + hei * 8 > window_height)
	
	microani_set(nameid, null, false, false, false, false, 1.5, false, 0.5)
	
	var textcolor, textalpha, bordercolor, borderalpha, chevroncolor, chevronalpha, fadealpha, animation;
	textcolor = merge_color(c_text_secondary, c_text_main, microani_arr[e_microani.HOVER])
	textcolor = merge_color(textcolor, c_accent, microani_arr[e_microani.ACTIVE])
	textcolor = merge_color(textcolor, c_text_tertiary, microani_arr[e_microani.DISABLED])
	textalpha = lerp(a_text_secondary, a_text_main, microani_arr[e_microani.HOVER])
	textalpha = lerp(textalpha, a_accent, microani_arr[e_microani.ACTIVE])
	textalpha = lerp(textalpha, a_text_tertiary, microani_arr[e_microani.DISABLED])
	fadealpha = microani_arr[e_microani.FADE]
	animation = current_microani
	
	// Caption
	if (type != e_menu.LIST_SEAMLESS)
	{
		draw_set_font(font_label)
		
		if (capwid = null && (!window_compact || app.panel_compact))
		{
			cap = string_limit(cap, dw)
			draw_label(cap, xx, yy - 3, fa_left, fa_top, textcolor, textalpha)
			if (tip != "")
				draw_help_circle(tip, xx + string_width(cap) + 4, yy - 5, disabled)
			yy += (label_height + 8)
		}
		else
		{
			if (capwid = null && window_compact)
			{
				cap = string_limit(cap, dw/3)
				capwid = dw/3
			}
			
			draw_label(cap, xx, yy + hei/2, fa_left, fa_middle, textcolor, textalpha)
			if (tip != "")
				draw_help_circle(tip, xx + string_width(cap) + 4, yy + (hei/2) - 10, disabled)
			wid -= capwid
			xx += capwid
		}
		
		animation.fade.value = 1
	}

	if (type != e_menu.LIST_SEAMLESS && tip != "")
		microani_set(nameid, null, false, false, false, false, 1.5, false, 0.5)
	
	if (menuactive)
	{
		if (type != e_menu.LIST_SEAMLESS)
		{
			xx = lerp(xx, max(dx, menuid.menu_x), menuid.menu_ani_ease)
			wid = lerp(wid, min(dw, menuid.menu_w), menuid.menu_ani_ease)
		}
		else
		{
			// Keep the button inside its container when the menu is wider
			var menux, menuwid;
			menux = max(xx, menuid.menu_x)
			menuwid = max(0, min(content_x + content_width, menuid.menu_x + menuid.menu_w) - menux)

			xx = lerp(xx, menux, menuid.menu_ani_ease)
			wid = lerp(wid, menuwid, menuid.menu_ani_ease)
		}
	}
	
	// Button
	bordercolor = merge_color(c_border, c_text_secondary, microani_arr[e_microani.HOVER])
	bordercolor = merge_color(bordercolor, c_accent, microani_arr[e_microani.PRESS])
	bordercolor = merge_color(bordercolor, c_accent, microani_arr[e_microani.ACTIVE])
	borderalpha = lerp(a_border, a_text_secondary, microani_arr[e_microani.HOVER])
	borderalpha = lerp(borderalpha, a_accent, microani_arr[e_microani.PRESS])
	borderalpha = lerp(borderalpha, a_accent, microani_arr[e_microani.ACTIVE])
	
	draw_box(xx, yy, wid, hei, false, c_input_background, draw_get_alpha())
	draw_outline(xx, yy, wid, hei, 1, bordercolor, borderalpha * fadealpha, true)
	
	draw_box_hover(xx, yy, wid, hei, microani_arr[e_microani.PRESS])
	
	// Mouse
	mouseon = (app_mouse_box(xx, yy, wid, hei) && !disabled && content_mouseon) || (menuactive && app_mouse_box(xx, yy, wid, hei, "menu"))
	if (mouseon)
		menu_button_mouseon = true
	
	if (mouseon)
		mouse_cursor = cr_handpoint
	
	if (showsearch && menu_search_tbx.text != "")
		text = ""
	
	// Item
	var item = list_item_add(text, null, caption, tex, icon, -1, null, false, false);
	item.disabled = disabled || showsearch
	
	if (type = e_menu.TRANSITION_LIST)
	{
		item.thumbnail_blend = c_text_secondary
		item.thumbnail_alpha = a_text_secondary
		item.thumbnail_backdrop = false
	}
	else
	{
		item.thumbnail_blend = texcolor
		item.thumbnail_alpha = texalpha
	}
	
	clipitem = (animation.goal_ease != 0.5 && !shader_clip_active)
	if (clipitem)
		clip_begin(xx, yy, wid, hei)
	
	list_item_draw(item, xx, yy + floor(((animation.goal_ease * 2) - 1) * 12), wid, hei, false, null, null, false)
	instance_destroy(item)
	
	if (clipitem)
		clip_end()
	
	// Search tbx
	if (showsearch)
	{
		var busyprev, mouseonprev;
		busyprev = window_busy
		mouseonprev = content_mouseon
		
		if (window_busy = "menu")
		{
			window_busy = menu_search_busy
			content_mouseon = true
		}
		
		if (mouseon && mouse_left_released && (window_focus != string(menu_search_tbx)))
		{
			window_focus = string(menu_search_tbx)
			app_mouse_clear()
		}
		
		if (textbox_draw(menu_search_tbx, xx + 8 + (28 * bool_to_float(tex != null)), yy + (hei/2) - 8, wid - 32, hei, true))
		{
			var m = menuid;
			menu_current = m
			menu_expose = (menu_search_tbx.text != "")
			menu_search = menu_search_tbx.text
			
			list_destroy(m.menu_list)
			
			if (type = e_menu.LIST || type = e_menu.LIST_SEAMLESS)
				m.menu_list = list_init(name)
			else if (type = e_menu.TIMELINE)
				m.menu_list = menu_timeline_init(m)
			else if (type = e_menu.BIOME)
				m.menu_list = menu_biome_init(m)
			
			m.menu_amount = m.menu_list = null ? 0 : ds_list_size(m.menu_list.item)
			
			if (m.menu_list != null)
				m.menu_list.show_ticks = false
			
			menu_search = ""
			menu_expose = false
		}
		
		menu_search_busy = window_busy
		
		window_busy = busyprev
		content_mouseon = mouseonprev
	}
	
	// Chevron
	chevroncolor = merge_color(c_text_tertiary, c_text_secondary, microani_arr[e_microani.HOVER])
	chevroncolor = merge_color(chevroncolor, c_accent, microani_arr[e_microani.ACTIVE])
	chevroncolor = merge_color(chevroncolor, c_text_tertiary, microani_arr[e_microani.DISABLED])
	chevronalpha = lerp(a_text_tertiary, a_text_secondary, microani_arr[e_microani.HOVER])
	chevronalpha = lerp(chevronalpha, a_accent, microani_arr[e_microani.ACTIVE])
	chevronalpha = lerp(chevronalpha, a_text_tertiary, microani_arr[e_microani.DISABLED])
	
	draw_image(spr_icons, icons.CHEVRON_DOWN_TINY, xx + wid - 12, yy + hei / 2, 1, 1, chevroncolor, chevronalpha * (1 - microani_arr[e_microani.CUSTOM_LINEAR]))
	draw_image(spr_icons, icons.CHEVRON_UP_TINY, xx + wid - 12, yy + hei / 2, 1, 1, chevroncolor, chevronalpha * microani_arr[e_microani.CUSTOM_LINEAR])
	
	// Disabled overlay
	draw_box(xx, yy, wid, hei, false, c_overlay, a_overlay * microani_arr[e_microani.DISABLED])
	
	current_microani = animation
	microani_update(mouseon, mouseon && mouse_left, (menuactive && !menuhide), disabled, ((menuactive && !menuhide) ? !flip : flip), 0.5)
	
	// Ctrl + Scroll
	if (!menuactive && mouseon && keyboard_check(vk_control) && mouse_wheel_step != 0)
	{
		menu_model_state = menu_model_state_current
		menu_block_state = menu_block_state_current
		
		menu_armor_piece = popup_armor_editor.piece_current
		menu_armor_piece_data = popup_armor_editor.piece_data_id
		
		var m = new_obj(obj_menu);
		m.menu_ani = 0
		m.menu_value = value
		m.menu_name = nameid
		m.menu_include_tl_edit = (m.menu_name != "timeline_editor/parent" &&
								  m.menu_name != "frame_editor/ik/target" &&
								  m.menu_name != "frame_editor/ik/angle_target")
		menu_current = m
		menu_expose = true
		
		var list;
		
		if (type = e_menu.LIST || type = e_menu.LIST_SEAMLESS || type = e_menu.TRANSITION_LIST)
			list = list_init(name)
		else if (type = e_menu.TIMELINE)
			list = menu_timeline_init(m)
		else if (type = e_menu.BIOME)
			list = menu_biome_init(m)
		
		if (type = e_menu.TRANSITION_LIST)
			script = action_tl_frame_transition
		
		menu_expose = false
		
		// Find index of chosen value
		var index = 0;
		item = null
		
		list_value_filter(list)

		if (ds_list_size(list.item) = 0)
		{
			list_destroy(list)
			instance_destroy(m)
			current_microani = animation
			return false
		}
		
		for (var i = 0; i < ds_list_size(list.item); i++)
		{
			var it = list.item[|i];
			
			if (it.script != null)
				continue
			
			if (it.value = value)
			{
				index = i
				break
			}
		}
		
		index += sign(mouse_wheel_step)
		index = mod_fix(index, ds_list_size(list.item))
		item = list.item[|index]
		
		list_item_script = script
		list_item_script_value = item.value
		list_item_temp_edit = temp_edit
		
		list_item_camera_effect_edit_type = camera_effect_type_edit
		
		animation.holding.init(1)
		animation.goal_ease = (sign(mouse_wheel_step) + 1) * .5
		
		list_destroy(list)
		instance_destroy(m)
		
		return true
	}
	
	// Update menu position
	if (menuactive)
	{
		menu_x = xx
		menu_y = yy
	}
	
	// Quick, re-open!
	if (mouseon && mouse_left_released && menuhide)
	{
		window_busy = "menu"
		window_focus = string(menu_search_tbx)
		
		menuid.menu_ani_type = "show"
		app_mouse_clear()
	}
	
	// Check click
	if (!menuactive && mouseon && mouse_left_released && !menuhide)
	{
		var m = null;
		for (var i = 0; i < ds_list_size(menu_list); i++)
		{
			if (menu_list[|i].menu_name = nameid)
			{
				m = menu_list[|i]
				break
			}
		}
		
		if (m = null)
			m = new_obj(obj_menu)
		
		m.menu_busy_prev = window_busy
		
		window_busy = "menu"
		window_focus = ""//string(menu_scroll_vertical)
		app_mouse_clear()
		
		m.menu_name = nameid
		m.menu_type = type
		m.menu_window = window_get_current()
		m.menu_temp_edit = temp_edit
		m.menu_script = script
		m.menu_value = value
		m.menu_ani = 0
		m.menu_ani_type = "show"
		m.menu_flip = flip
		m.menu_x = xx
		m.menu_x_start = xx
		m.menu_y = yy
		m.menu_w = wid
		m.menu_w_start = wid
		m.menu_button_h = hei
		m.menu_item_w = wid
		m.menu_item_h = m.menu_button_h
		m.menu_include_tl_edit = (m.menu_name != "timeline_editor/parent" &&
								  m.menu_name != "frame_editor/ik/target" &&
								  m.menu_name != "frame_editor/ik/angle_target")
		m.menu_model_armor_variant = menu_model_armor_variant
		m.menu_camera_effect_edit_type = camera_effect_type_edit
		m.menu_margin = 0//8
		m.menu_transition = null
		m.menu_steps = 0
		m.menu_floating = false
		
		m.content_x = content_x
		m.content_width = content_width
		
		menu_current = m
		menu_expose = false
		
		// Init
		menu_model_state = menu_model_state_current
		menu_block_state = menu_block_state_current
		
		menu_armor_piece = popup_armor_editor.piece_current
		menu_armor_piece_data = popup_armor_editor.piece_data_id
		
		if (type != e_menu.TRANSITION_LIST)
			window_focus = string(menu_search_tbx)
		
		if (type = e_menu.LIST || type = e_menu.LIST_SEAMLESS)
			m.menu_list = list_init(name)
		else if (type = e_menu.TIMELINE)
			m.menu_list = menu_timeline_init(m)
		else if (type = e_menu.BIOME)
			m.menu_list = menu_biome_init(m)
		
		m.menu_amount = m.menu_list = null ? 0 : ds_list_size(m.menu_list.item)
		
		if (m.menu_list != null)
			m.menu_list.show_ticks = false
		
		// Flip
		if (m.menu_flip)
			m.menu_show_amount = floor((m.menu_y * 0.9) / m.menu_item_h)
		else
			m.menu_show_amount = floor(((window_height - (m.menu_y + m.menu_button_h)) * 0.9) / m.menu_item_h)
		
		with (m)
			menu_focus_selected()

		current_microani = animation
		
		menu_popup = popup_current
		return true
	}
	
	current_microani = animation
	return false
}
