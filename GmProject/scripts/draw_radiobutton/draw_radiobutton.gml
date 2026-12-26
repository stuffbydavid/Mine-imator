/// @arg name
/// @arg x
/// @arg y
/// @arg value
/// @arg active
/// @arg script

function draw_radiobutton(name, xx, yy, value, active, script)
{
	var text, w, h, mouseon, mouseclick;
	text = text_get(name)
	
	draw_set_font(font_label)
	
	w = 20 + string_width(text)
	h = ui_small_height
	
	mouseon = app_mouse_box(xx, yy, w, h) && content_mouseon && (window_busy = "")
	mouseclick = mouseon && mouse_left
	
	if (mouseon)
		mouse_cursor = cr_handpoint
	
	microani_set(name, script, mouseon, mouseclick, active)
	
	var focus, onhover, offcolor, offalpha, oncolor, onalpha, color, alpha;
	focus = microani_arr[e_microani.FOCUS]
	onhover = microani_arr[e_microani.HOVER] * microani_arr[e_microani.ACTIVE]
	offcolor = merge_color(c_text_secondary, c_text_main, microani_arr[e_microani.HOVER])
	offalpha = lerp(a_text_secondary, a_text_main, microani_arr[e_microani.HOVER])
	
	oncolor = merge_color(c_accent, c_accent_hover, onhover)
	oncolor = merge_color(oncolor, c_accent_pressed, microani_arr[e_microani.ACTIVE_PRESS])
	onalpha = lerp(a_accent, a_accent_hover, onhover)
	onalpha = lerp(onalpha, a_accent_pressed, microani_arr[e_microani.ACTIVE_PRESS])
	
	color = merge_color(offcolor, oncolor, focus)
	alpha = lerp(offalpha, onalpha, focus)
	
	// Ring
	var ringx, ringy, ringw;
	ringx = xx + 8
	ringy = yy + h/2
	ringw = lerp(2, 5.5, microani_arr[e_microani.ACTIVE])
	ringw = lerp(ringw, 3.5, microani_arr[e_microani.PRESS])
	draw_circle_ext(ringx, ringy, 8 - ringw/2, ringw, 32, color, alpha)
	
	// Click outline
	if (microani_arr[e_microani.PRESS] > 0)
		draw_circle_ext(ringx, ringy, 9, 2, 32, c_hover, a_hover * microani_arr[e_microani.PRESS])
	
	// Label
	draw_label(text, xx + 20, yy + h/2, fa_left, fa_middle, c_text_secondary, a_text_secondary)
	
	microani_update(mouseon, mouseclick, active)
	
	if (mouseon && mouse_left_released)
	{
		if (script != null)
			script_execute(script, value)
		
		return true
	}
}
