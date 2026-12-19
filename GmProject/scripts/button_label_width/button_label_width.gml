/// @desc Returns a label button's width with its icon and padding on each side.

function button_label_width(name, icon = null, padding = button_padding_x, font = null)
{
	var prevfont, wid;
	prevfont = draw_get_font()
	
	if (font = null)
		font = font_button

	draw_set_font(font)
	
	wid = string_width(text_get(name)) + padding * 2
	if (icon != null)
		wid += 32
	
	draw_set_font(prevfont)

	return wid
}
