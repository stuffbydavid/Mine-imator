/// @arg name
/// @arg x
/// @arg y
/// @arg active
/// @arg script
/// @arg [tip]
/// @arg [disabled]
/// @arg [labelononly]

function draw_switch(name, xx, yy, active, script, tip = "", disabled = false, labelononly = false)
{
	var text, switchx, switchy, w, h;
	text = text_get(name)
	w = dw
	h = ui_small_height
	switchx = (xx + dw - 22)
	switchy = (yy + (h/2) - 7)
	
	if (xx + w < content_x || xx > content_x + content_width || yy + h < content_y || yy > content_y + content_height)
		return 0
	
	// Mouse
	var mouseon, mouseclick, pressed, thumbgoal, labelon, labelclick;
	labelon = labelononly && app_mouse_box(xx - 4, yy - 4, w / 2 + 4, h + 8)
	labelclick = labelon && content_mouseon && !disabled && mouse_left_released
	mouseon = app_mouse_box(xx + (labelononly ? w / 2 : -4), yy - 4, labelononly ? w / 2 + 2 : w + 6, h + 8) && content_mouseon && !disabled && !labelon
	mouseclick = mouseon && mouse_left
	pressed = false
	
	if (mouseon)
	{
		if (mouse_left || mouse_left_released)
			pressed = true
		
		mouse_cursor = cr_handpoint
	}
	else if (labelon && content_mouseon && !disabled)
		mouse_cursor = cr_handpoint
	
	if (pressed)
		thumbgoal = 0.5
	else if (active)
		thumbgoal = 1
	else
		thumbgoal = 0
	
	// Set micro animation before drawing
	microani_set(name, script, mouseon, mouseclick, active, disabled, false, thumbgoal)
	
	// Draw background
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
	
	draw_box(switchx, switchy, 20, 14, false, color, alpha)
	
	// Draw button
	var buttonx, buttony;
	buttonx = switchx + 2 + round(8 * microani_arr[e_microani.GOAL_EASE])
	buttony = switchy + 2
	draw_box(buttonx, buttony, 8, 10, false, c_button_text, 1)
	draw_box_bevel(buttonx, buttony, 8, 10, 1, setting_theme.name = "light")
	
	// Draw hover outline
	draw_box_hover(switchx, switchy, 20, 14, microani_arr[e_microani.PRESS])
	
	// Label
	draw_set_font(font_label)
	draw_label(string_limit(text, w - 32), xx, yy + (h/2), fa_left, fa_middle, lerp(c_text_secondary, c_text_tertiary, microani_arr[e_microani.DISABLED]), lerp(a_text_secondary, a_text_tertiary, microani_arr[e_microani.DISABLED]))
	
	microani_update(mouseon, mouseclick, active, disabled, false, thumbgoal)
	
	draw_help_circle(tip, xx + string_width(text) + 4, yy + (h/2) - 10, disabled)
	
	// Press
	if (pressed && mouse_left_released)
	{
		if (script != null)
			script_execute(script, !active)
		
		return true
	}
	if (labelclick)
		return true
}
