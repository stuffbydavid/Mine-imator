/// @desc Displays togglebutton options.
/// @arg name
/// @arg x
/// @arg y
/// @arg [labels]
/// @arg [showcaption]
/// @arg [tip]

function draw_togglebutton(name, xx, yy, labels = true, showcaption = true, tip = "")
{
	var h, w, buttonx, buttony, buttonh, buttoncount, buttoncols, buttonrows, buttonsize;
	var mouseon, script, scriptvalue, axis;
	
	h = ui_large_height + (label_height + 8)
	w = dw
	buttoncount = array_length(togglebutton_group)
	
	if (buttoncount = 0 || xx + w < content_x || xx > content_x + content_width || yy + h < content_y || yy > content_y + content_height)
	{
		togglebutton_group = []
		togglebutton_columns = null
		return 0
	}
	
	// Label
	if (showcaption)
	{
		draw_set_font(font_label)
		var caption = string_limit(text_get(name), dw - (tip != "" ? 24 : 0));
		draw_label(caption, xx, yy - 3, fa_left, fa_top, c_text_secondary, a_text_secondary)
		if (tip != "")
			draw_help_circle(tip, xx + string_width(caption) + 4, yy - 5, false, name + "/help")
		yy += (label_height + 8)
	}
	
	buttonx = xx
	buttony = yy
	buttonh = ui_large_height
	
	if (buttoncount > 3)
		buttoncols = togglebutton_columns > 0 ? togglebutton_columns : 2
	else
		buttoncols = buttoncount
	buttonrows = ceil(buttoncount / buttoncols)
	buttonsize = w / buttoncols
	mouseon = false
	script = null
	scriptvalue = null
	axis = X
	
	// Draw frame
	draw_box(xx, yy, w, buttonh * buttonrows, false, c_level_top, draw_get_alpha())
	draw_outline(xx, yy, w, buttonh * buttonrows, 1, c_border, a_border, true)
	for (var i = 1; i < buttonrows; i++)
		draw_line_ext(xx, yy + buttonh * i, xx + w, yy + buttonh * i, c_border, a_border)
		
	for (var i = 0; i < buttoncount; i++)
	{	
		if (i > 0)
			draw_box(buttonx, buttony + 1, 1, buttonh - 2, false, c_border, a_border)
		
		if ((i + 1) % buttoncols = 0)
		{
			buttonx = xx
			buttony += buttonh
		}
		else
			buttonx += buttonsize
	}
	buttonx = xx
	buttony = yy
	
	// Draw combo buttons
	var boxwid, button;
	for (var i = 0; i < buttoncount; i++)
	{	
		button = togglebutton_group[i]
		boxwid = buttonsize
		
		if (i = buttoncount - 1 && buttonrows > 1 && buttoncount % 2 = 1)
			boxwid = w
		else if ((i % buttoncols) < (buttoncols - 1))
			boxwid += 1
		mouseon = false
		
		if (app_mouse_box(buttonx, buttony, boxwid, buttonh) && content_mouseon)
			mouseon = true
		
		if (mouseon)
			mouse_cursor = cr_handpoint
		
		microani_set(name + button[e_togglebutton.NAME], null, mouseon, mouseon && mouse_left, button[e_togglebutton.ACTIVE])
		
		// Draw base button
		var focus, backcolor, backalpha, linecolor, linealpha, contentcolor, contentalpha;
		focus = max(microani_arr[e_microani.PRESS], microani_arr[e_microani.ACTIVE])
		
		backcolor = merge_color(c_overlay, c_accent_overlay, focus)
		backalpha = lerp(0, a_overlay, microani_arr[e_microani.HOVER])
		backalpha = lerp(backalpha, a_accent_overlay, focus)
		backalpha = lerp(backalpha, 0, microani_arr[e_microani.DISABLED])
		
		contentcolor = merge_color(c_text_secondary, c_text_main, microani_arr[e_microani.HOVER])
		contentcolor = merge_color(contentcolor, c_accent, focus)
		contentalpha = lerp(a_text_secondary, a_text_main, microani_arr[e_microani.HOVER])
		contentalpha = lerp(contentalpha, 1, focus)
		
		linecolor = merge_color(c_border, c_text_tertiary, microani_arr[e_microani.HOVER])
		linecolor = merge_color(linecolor, c_accent, focus)
		linealpha = lerp(0, a_text_tertiary, microani_arr[e_microani.HOVER])
		linealpha = lerp(linealpha, a_accent, focus)
		
		draw_box(buttonx, buttony, boxwid, buttonh, false, backcolor, backalpha)
		
		var icon, buttonname, totalwidth, startx;
		icon = button[e_togglebutton.ICON]
		
		draw_set_font(font_button)
		buttonname = string_limit((labels ? string(button[e_togglebutton.TEXT]) : ""), boxwid - 16)
		totalwidth = (labels ? string_width(buttonname) : 0) + (icon = null ? 0 : 24 + 8)
		startx = floor(buttonx + (boxwid/2) - (totalwidth/2))
		
		if (buttonname = "" || !labels)
		{
			totalwidth = 24
			startx = floor(buttonx + (boxwid/2) - (totalwidth/2))
		}
		
		// Icon
		if (icon != null)
		{
			draw_image(spr_icons, icon, startx + 12, buttony + (buttonh/2), 1, 1, contentcolor, contentalpha)
			startx += 24 + 8
		}
		
		// Text
		if (labels)
		{
			draw_set_font(font_button)
			draw_label(buttonname, startx, buttony + (buttonh/2), fa_left, fa_middle, contentcolor, contentalpha)
		}
		
		// Outline
		draw_outline(buttonx, buttony, boxwid, buttonh, 1, c_level_middle, max(focus, microani_arr[e_microani.HOVER]), true)
		draw_outline(buttonx, buttony, boxwid, buttonh, 1, linecolor, linealpha, true)
		
		draw_box_hover(buttonx, buttony, boxwid, buttonh, microani_arr[e_microani.PRESS])
		
		microani_update(mouseon && !mouse_left, mouseon && mouse_left, button[e_togglebutton.ACTIVE])
		
		// Execute script with value
		if (mouseon && mouse_left_released)
		{
			if (button[e_togglebutton.SCRIPT] != null)
			{
				script = button[e_togglebutton.SCRIPT]
				scriptvalue = button[e_togglebutton.VALUE]
				axis = button[e_togglebutton.AXIS]
			}
		}
		
		if ((i + 1) % buttoncols = 0)
		{
			buttonx = xx
			buttony += buttonh
		}
		else
			buttonx += buttonsize
	}
	
	buttonx = xx
	
	// Execute script
	if (script != null)
	{
		axis_edit = axis
		
		if (scriptvalue != null)
			script_execute(script, scriptvalue)
		else
			script_execute(script)
		
		axis_edit = X
	}
	
	// Clear togglebutton options
	togglebutton_group = []
	togglebutton_columns = null
}
