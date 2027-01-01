/// @arg name
/// @arg x
/// @arg y
/// @arg active
/// @arg script
/// @arg [tip]
/// @arg [label]

function draw_checkbox(name, xx, yy, active, script, tip = "", label = null)
{
	var text, w, h, pressed;
	
	if (label != null)
		text = label
	else
		text = text_get(name)
	
	draw_set_font(font_label)
	
	w = 32 + string_width(text)
	h = ui_small_height
	
	if (xx + w < content_x || xx > content_x + content_width || yy + h < content_y || yy > content_y + content_height)
		return 0
	
	// Mouse
	var mouseon, mouseclick;
	mouseon = app_mouse_box(xx, yy, w, h) && content_mouseon && (window_busy = "")
	mouseclick = mouseon && mouse_left
	
	pressed = false
	
	if (mouseon)
	{
		if (mouse_left || mouse_left_released)
			pressed = true
		
		mouse_cursor = cr_handpoint
	}
	
	// Set micro animation before drawing
	microani_set(name, script, mouseon, mouseclick, active)
	
	var checkboxx, checkboxy;
	checkboxx = xx
	checkboxy = yy + (h/2) - 8
	
	var focus, offcolor, offalpha, oncolor, onalpha, color, alpha;
	focus = microani_arr[e_microani.FOCUS]
	offcolor = merge_color(c_text_secondary, c_text_main, microani_arr[e_microani.HOVER])
	offalpha = lerp(a_text_secondary, a_text_main, microani_arr[e_microani.HOVER])
	
	oncolor = merge_color(c_accent, c_accent_hover, microani_arr[e_microani.HOVER] * microani_arr[e_microani.ACTIVE])
	oncolor = merge_color(oncolor, c_accent_pressed, microani_arr[e_microani.ACTIVE_PRESS])
	onalpha = lerp(a_accent, a_accent_hover, microani_arr[e_microani.HOVER] * microani_arr[e_microani.ACTIVE])
	onalpha = lerp(onalpha, a_accent_pressed, microani_arr[e_microani.ACTIVE_PRESS])
	
	color = merge_color(offcolor, oncolor, focus)
	alpha = lerp(offalpha, onalpha, focus)
	
	color = merge_color(color, c_text_tertiary, microani_arr[e_microani.DISABLED])
	alpha = lerp(alpha, a_text_tertiary, microani_arr[e_microani.DISABLED])
	
	// Draw checkbox, fading in the next pixel of the fill
	var fill, fillpixels;
	fill = 2 + (6 * microani_arr[e_microani.ACTIVE])
	fillpixels = floor(fill)
	draw_outline(checkboxx, checkboxy, 16, 16, fillpixels, color, alpha, true)
	draw_outline(checkboxx + fillpixels, checkboxy + fillpixels, 16 - fillpixels * 2, 16 - fillpixels * 2, 1, color, alpha * (fill - fillpixels), true)
	draw_image(spr_checkbox_tick, 0, checkboxx + 8, checkboxy + 8, 1, 1, c_level_middle, microani_arr[e_microani.ACTIVE])
	
	// Draw hover outline
	draw_box_hover(checkboxx, checkboxy, 16, 16, microani_arr[e_microani.PRESS])
	
	// Label
	var shortlabel = string_limit(text, dw - (tip != "" ? 48 : 24));
	draw_label(shortlabel, xx + 24, yy + (h/2), fa_left, fa_middle, c_text_secondary, a_text_secondary)
	
	microani_update(mouseon, mouseclick, active)
	
	if (string_width(shortlabel) < dw - 28)
		draw_help_circle(tip, xx + 24 + string_width(shortlabel) + 4, yy + (h/2) - 10, false, name + "/help")
	
	// Press
	if (pressed && mouse_left_released)
	{
		if (script != null)
			script_execute(script, !active)
		
		return true
	}
}
