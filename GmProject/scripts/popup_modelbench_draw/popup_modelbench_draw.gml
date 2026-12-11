function popup_modelbench_draw()
{
	dy += 8
	
	// Screenshot
	draw_image(spr_modelbench_ad, 0, dx + dw / 2, dy)
	dy += sprite_get_height(spr_modelbench_ad) + 8
	
	// Info
	draw_label(string_limit_ext(text_get("modelbench/info"), dw + 24, dh), dx + dw / 2, dy, fa_center, fa_top, c_text_main, a_text_main, font_value)
	dy += 34 + 30
	
	// Don't show again
	var checkboxwid;
	tab_control_checkbox()
	draw_set_font(font_label)
	checkboxwid = 32 + string_width(text_get("modelbench/dont_show"));
	
	if (draw_checkbox("modelbench/dont_show", dx + (dw - checkboxwid) / 2, dy, popup_modelbench.hidden, null))
		popup_modelbench.hidden = !popup_modelbench.hidden
	
	tab_next()
}
