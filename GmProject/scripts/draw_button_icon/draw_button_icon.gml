/// @arg name
/// @arg x
/// @arg y
/// @arg width
/// @arg height
/// @arg value
/// @arg icon
/// @arg [script]
/// @arg [disabled]
/// @arg [tip]
/// @arg [sprite]
/// @arg [background]
/// @arg [busy]

function draw_button_icon(name, xx, yy, wid, hei, value, icon, script = null, disabled = false, tip = "", spr = null, background = false, busy = "")
{
	if (spr = null)
		spr = spr_icons
	
	if (tip != "")
		tip_set(text_get(tip), xx, yy, wid, hei)
	
	if (xx + wid < content_x || xx > content_x + content_width || yy + hei < content_y || yy > content_y + content_height)
		return 0

	if (background)
	{
		draw_box(xx - 4, yy - 4, wid + 8, hei + 8, false, c_level_middle, 1)
		draw_outline(xx - 4, yy - 4, wid + 8, hei + 8, 1, c_border, a_border, true)
	}
	
	var mouseon, animated, image;
	mouseon = (content_mouseon && !disabled && app_mouse_box(xx, yy, wid, hei, busy))
	animated = (spr != spr_icons && spr != null && icon = null && sprite_get_number(spr) > 1)
	image = ((wid != hei) && spr != spr_icons && spr != null && icon = null)
	
	if (mouseon)
		mouse_cursor = cr_handpoint
	
	microani_set(name, script, mouseon, mouseon && mouse_left, value)
	
	// Hover outline
	draw_box_hover(xx, yy, wid, hei, microani_arr[e_microani.PRESS])
	
	// Background
	var onbackcolor, onbackalpha, offbackcolor, offbackalpha;
	offbackcolor = c_overlay
	offbackcolor = merge_color(offbackcolor, c_accent_overlay, microani_arr[e_microani.PRESS])
	offbackalpha = lerp(0, a_overlay, microani_arr[e_microani.HOVER])
	offbackalpha = lerp(offbackalpha, a_accent_overlay, microani_arr[e_microani.PRESS])
	
	onbackcolor = merge_color(c_accent_overlay, c_overlay, microani_arr[e_microani.HOVER])
	onbackcolor = merge_color(onbackcolor, c_accent_overlay, microani_arr[e_microani.PRESS])
	onbackalpha = lerp(a_accent_overlay, a_overlay, microani_arr[e_microani.HOVER])
	onbackalpha = lerp(onbackalpha, a_accent_overlay, microani_arr[e_microani.PRESS])
	
	onbackcolor = merge_color(offbackcolor, onbackcolor, microani_arr[e_microani.ACTIVE] * !animated)
	onbackalpha = lerp(offbackalpha, onbackalpha, microani_arr[e_microani.ACTIVE] * !animated)
	onbackalpha = lerp(onbackalpha, 0, microani_arr[e_microani.DISABLED])
	
	var oniconcolor, oniconalpha;
	var disabledbuttonalpha = 0.5;
	if (app.button_icon_bright)
	{
		oniconcolor = merge_color(theme_darker.text_secondary, theme_darker.text_main, microani_arr[e_microani.HOVER])
		oniconcolor = merge_color(oniconcolor, theme_darker.text_tertiary, microani_arr[e_microani.DISABLED])
		oniconalpha = lerp(a_text_secondary, a_text_main, microani_arr[e_microani.HOVER])
		oniconalpha = lerp(oniconalpha, a_text_tertiary, microani_arr[e_microani.DISABLED])
	}
	else
	{
		var officoncolor, officonalpha, dropdown;
		dropdown = (icon = icons.CHEVRON_DOWN_TINY)
		officoncolor = merge_color(dropdown ? c_text_tertiary : c_text_secondary, c_text_main, microani_arr[e_microani.HOVER])
		officoncolor = merge_color(officoncolor, c_accent, microani_arr[e_microani.PRESS])
		officonalpha = lerp(dropdown ? a_text_tertiary : a_text_secondary, a_text_main, microani_arr[e_microani.HOVER])
		officonalpha = lerp(officonalpha, 1, microani_arr[e_microani.PRESS])

		oniconcolor = merge_color(c_accent, c_accent_hover, microani_arr[e_microani.HOVER])
		oniconcolor = merge_color(oniconcolor, c_accent_pressed, microani_arr[e_microani.PRESS])
		oniconalpha = merge_color(a_accent, a_accent_hover, microani_arr[e_microani.HOVER])
		oniconalpha = merge_color(oniconalpha, a_accent_pressed, microani_arr[e_microani.PRESS])

		oniconcolor = merge_color(officoncolor, oniconcolor, microani_arr[e_microani.ACTIVE] * !animated)
		oniconalpha = lerp(officonalpha, oniconalpha, microani_arr[e_microani.ACTIVE] * !animated)
		oniconcolor = merge_color(oniconcolor, c_text_tertiary, microani_arr[e_microani.DISABLED])
		oniconalpha = lerp(oniconalpha, a_text_tertiary * disabledbuttonalpha, microani_arr[e_microani.DISABLED])
	}
	
	draw_box(xx, yy, wid, hei, false, onbackcolor, onbackalpha)
	
	if (image)
		draw_image(spr, 0, xx, yy, 1, 1, oniconcolor, oniconalpha)
	else if (animated) // Animated icon(if 'icon' is a spr)
	{
		var frame = floor((sprite_get_number(spr) - 1) * microani_arr[e_microani.ACTIVE]);
		draw_image(spr, frame, xx + wid/2, yy + hei/2, 1, 1, oniconcolor, oniconalpha)
	}
	else // Icon
		draw_image(spr, icon, xx + wid/2, yy + hei/2, 1, 1, oniconcolor, oniconalpha)
	
	microani_update(mouseon, mouseon && mouse_left, value, disabled)
	
	if (mouseon && mouse_left_released)
	{
		if (script != null)
			script_execute(script, !value)
		
		app_mouse_clear()
		
		return true
	}
}
