/// @arg category
/// @arg x
/// @arg y
/// @arg width
/// @arg height

function draw_subheader(cat, xx, yy, w, h)
{
	var mouseon, cap, iconframe;
	
	draw_set_font(font_subheading)
	cap = string_limit(text_get(cat.name), dw - (h + 4))
	
	mouseon = app_mouse_box(xx, yy, w, h) && content_mouseon
	
	microani_set(cat.name + "close", null, false, false, cat.show, false)
	
	var focus, offcolor, oncolor, color, alpha, frame;
	focus = microani_arr[e_microani.FOCUS]
	
	offcolor = merge_color(c_text_tertiary, c_text_secondary, microani_arr[e_microani.HOVER])
	oncolor = merge_color(c_accent, c_accent_hover, microani_arr[e_microani.HOVER] * microani_arr[e_microani.ACTIVE])
	oncolor = merge_color(oncolor, c_accent_pressed, microani_arr[e_microani.ACTIVE_PRESS])
	color = merge_color(offcolor, oncolor, focus)
	
	alpha = lerp(a_text_tertiary, a_text_secondary, microani_arr[e_microani.HOVER])
	alpha = lerp(alpha, a_accent, focus)
	
	frame = floor((sprite_get_number(spr_chevron_ani) - 1) * microani_arr[e_microani.ACTIVE])
	
	if (is_array(cat.icon))
		iconframe = (setting_theme.dark ? cat.icon[1] : cat.icon[0])
	else
		iconframe = cat.icon
	
	draw_image(spr_chevron_ani, frame, xx + w - 11, yy + h/2, 1, 1, color, alpha)
	
	if (app.panel_compact)
		draw_label(cap, xx + 4, yy + h/2, fa_left, fa_middle, color, alpha)
	else
	{
		draw_image(spr_icons, iconframe, xx + 12, yy + h/2, 1, 1, color, alpha)
		draw_label(cap, xx + 26, yy + h/2, fa_left, fa_middle, color, alpha)
	}
	
	microani_update(mouseon, (mouseon && mouse_left), cat.show)
	
	if (mouseon)
	{
		mouse_cursor = cr_handpoint
		
		if (mouse_left_released)
			cat.show = !cat.show
	}
}
