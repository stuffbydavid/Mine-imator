/// @arg name
/// @arg x
/// @arg y
/// @arg [width]
/// @arg [icon]
/// @arg [type]
/// @arg [script]
/// @arg [anchor]
/// @arg [disabled]
/// @arg [padding]

function draw_button_label(name, xx, yy, wid = null, icon = null, type = e_button.NORMAL, script = null, anchor = e_anchor.LEFT, disabled = false, padding = button_padding_x)
{
	var font, cap, contentwid, hei;
	cap = text_get(name)
	
	if (type = e_button.FILLED_BIG || type = e_button.NORMAL_BIG)
	{
		hei = 48
		font = font_button
	}
	else if (type = e_button.TOOLBAR)
	{
		hei = toolbar_size
		font = font_value
	}
	else if (type = e_button.IMPORT_SELECTION)
	{
		hei = 64
		font = font_heading_big
	}
	else
	{
		hei = 34
		font = font_button
	}
	
	// Calculate width/position
	draw_set_font(font)
	contentwid = button_label_width(name, icon, 0, font)
	
	if (wid = null)
		wid = contentwid + padding * 2
	
	if (anchor = e_anchor.CENTER)
		xx = xx - floor(wid/2)
	else if (anchor = e_anchor.RIGHT)
		xx -= wid
	
	if (yy > content_y + content_height || yy + hei < content_y || xx > content_x + content_width || xx + wid < content_x)
	{
		current_microani = microani_offscreen
		return 0
	}
	
	var mouseon, mouseclick;
	
	mouseon = app_mouse_box(xx, yy, wid, hei) && content_mouseon && !disabled
	mouseclick = mouseon && mouse_left
	microani_set(name, script, mouseon, mouseclick, false, disabled)
	
	if (mouseon)
		mouse_cursor = cr_handpoint
	
	var focus, backcolor, backalpha, linecolor, linealpha, contentcolor, contentalpha, contentx;
	focus = microani_arr[e_microani.FOCUS]
	
	if (type = e_button.FILLED || type = e_button.FILLED_BIG || type = e_button.IMPORT_SELECTION)
	{
		backcolor = merge_color(c_accent, c_accent_hover, microani_arr[e_microani.HOVER])
		backcolor = merge_color(backcolor, c_accent_pressed, focus)
		backcolor = merge_color(backcolor, c_text_tertiary, microani_arr[e_microani.DISABLED])
		backalpha = lerp(1, a_text_tertiary, microani_arr[e_microani.DISABLED])
		
		contentcolor = c_button_text
		contentalpha = a_button_text
	}
	else
	{
		backcolor = merge_color(c_overlay, c_accent_overlay, focus)
		backalpha = lerp(0, a_overlay, microani_arr[e_microani.HOVER])
		backalpha = lerp(backalpha, a_accent_overlay, focus)
		backalpha = lerp(backalpha, 0, microani_arr[e_microani.DISABLED])
		
		contentcolor = merge_color(c_text_secondary, c_text_main, microani_arr[e_microani.HOVER])
		contentcolor = merge_color(contentcolor, c_accent, focus)
		contentcolor = merge_color(contentcolor, c_text_tertiary, microani_arr[e_microani.DISABLED])
		contentalpha = lerp(a_text_secondary, a_text_main, microani_arr[e_microani.HOVER])
		contentalpha = lerp(contentalpha, 1, focus)
		contentalpha = lerp(contentalpha, a_text_tertiary, microani_arr[e_microani.DISABLED])
		
		linecolor = merge_color(c_border, c_accent, focus)
		linealpha = lerp(a_border, a_accent, focus)
	}
	
	// Background
	draw_box(xx, yy, wid, hei, false, backcolor, backalpha)
	
	// Bevel
	if (type = e_button.FILLED || type = e_button.FILLED_BIG || type = e_button.IMPORT_SELECTION)
		draw_box_bevel(xx, yy, wid, hei, 1)
	
	// Background
	if (type = e_button.NORMAL || type = e_button.NORMAL_BIG)
	{
		draw_box(xx, yy, wid, hei, false, c_level_top, draw_get_alpha())
		draw_outline(xx, yy, wid, hei, 1, linecolor, linealpha, 1)
	}
	
	// Focus ring
	draw_box_hover(xx, yy, wid, hei, microani_arr[e_microani.PRESS])
	
	contentx = floor(xx + (wid - contentwid) / 2)
	
	// Draw icon
	if (icon != null)
	{
		draw_image(spr_icons, icon, contentx + 12, yy + hei/2, 1, 1, contentcolor, contentalpha)
		contentx += 32
	}
	
	// Draw label
	draw_label(cap, contentx, yy + hei/2, fa_left, fa_middle, contentcolor, contentalpha)
	
	microani_update(mouseon, mouseclick, false, disabled)
	
	if (mouseon && mouse_left_released)
	{
		if (script != null)
			script_execute(script)
		
		return true
	}
}
