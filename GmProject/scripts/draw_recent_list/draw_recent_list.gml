/// @arg x
/// @arg y
/// @arg width
/// @arg height
/// @arg scrollbar
/// @desc Draws a scrollable list of recent projects.

function draw_recent_list(xx, yy, wid, hei, sb)
{
	var itemheight, padding, thumbwidth, thumbheight;
	itemheight = 72
	padding = 8
	thumbwidth = 128
	thumbheight = 56
	
	if (recent_list_update)
	{
		recent_update()
		recent_save()
		recent_list_update = false
	}
	
	// No recent or searched projects
	if (recent_list_amount_display = 0)
	{
		draw_label(text_get(recent_list_amount = 0 ? "recent/none" : "recent/search_none"), floor(xx + wid / 2), floor(yy + hei / 2), fa_center, fa_middle, c_text_secondary, a_text_secondary, font_body_big)
		return 0
	}
	
	// Scrollbar
	scrollbar_draw(sb, e_scroll.VERTICAL, xx + wid - 12, yy, hei, recent_list_amount_display * itemheight)
	
	if (sb.needed)
	{
		wid -= 12
		window_scroll_focus = string(sb)
	}
	
	var nameheight, timeheight, namey, timey;
	draw_set_font(font_label)
	nameheight = string_height("A")
	draw_set_font(font_value)
	timeheight = string_height("A")
	namey = floor((itemheight - (nameheight + timeheight)) / 2)
	timey = namey + nameheight
	
	var listmouseon, itemy, textx, textwid, removex;
	listmouseon = content_mouseon && app_mouse_box(xx, yy, wid, hei) && !sb.mouseon
	textx = padding + thumbwidth + 12
	removex = xx + wid - 12 - 24
	textwid = (removex - 8) - (xx + textx)
	
	for (var i = floor(sb.value / itemheight); i < recent_list_amount_display; i++)
	{
		itemy = yy + (i * itemheight) - sb.value
		
		if (itemy >= yy + hei)
			break
		
		var visy, vish;
		visy = max(itemy, yy)
		vish = min(itemy + itemheight, yy + hei) - visy
		
		var item, hover, removey, mouseon;
		item = recent_list_display[|i]
		hover = listmouseon && app_mouse_box(xx, visy, wid, vish)
		removey = itemy + (itemheight - 24) / 2
		mouseon = hover && !app_mouse_box(removex, removey, 24, 24)
		
		microani_set("recent_list" + string(sb) + "_" + string(item), null, hover, mouseon && mouse_left, false)
		draw_box(xx, visy, wid, vish, false, c_overlay, a_overlay * microani_arr[e_microani.HOVER])
		draw_box_hover(xx, visy, wid, vish, microani_arr[e_microani.HOVER])
		draw_box(xx, visy, wid, vish, false, c_accent_overlay, a_accent_overlay * microani_arr[e_microani.PRESS])
		microani_update(hover, mouseon && mouse_left, false)
		
		// Thumbnail
		var thumbx, thumby, cliptop, clipbottom;
		thumbx = xx + padding
		thumby = itemy + padding
		cliptop = max(thumby, yy)
		clipbottom = min(thumby + thumbheight, yy + hei)
		
		if (clipbottom > cliptop)
		{
			clip_end()
			clip_begin(thumbx, cliptop, thumbwidth, clipbottom - cliptop)
			draw_image_box_cover(item.thumbnail != null ? item.thumbnail : spr_missing_thumbnail, thumbx, thumby, thumbwidth, thumbheight)
			clip_end()
			clip_begin(content_x, content_y, content_width, content_height)
		}
		
		// Name and last opened
		clip_end()
		clip_begin(xx, yy, wid, hei)

		draw_set_font(font_label)
		draw_label(string_limit(item.name, textwid), xx + textx, itemy + namey, fa_left, fa_top, c_text_main, a_text_main, font_label)

		draw_set_font(font_value)
		draw_label(string_limit(recent_time_string(item.last_opened), textwid), xx + textx, itemy + timey, fa_left, fa_top, c_text_tertiary, a_text_tertiary, font_value)

		clip_end()
		clip_begin(content_x, content_y, content_width, content_height)
		
		// Remove
		if (hover && removey >= yy)
		{
			if (draw_button_icon("recent_list/remove" + string(sb) + "_" + string(item), removex, removey, 24, 24, false, icons.DELETE, null, false, "tooltip/remove"))
				action_recent_remove(item)
		}
		
		if (mouseon)
		{
			mouse_cursor = cr_handpoint
			
			if (mouse_left_released)
			{
				// Asks to save changes first, if a project is open
				if (action_toolbar_open(item.filename))
				{
					window_state = ""
					popup_close()
					return 0
				}
			}
		}
	}
	
	}
	var gradalpha, scrollleft;
	gradalpha = .25 * percent(sb.value, 0, 25)
	draw_gradient(xx, yy, wid, 16, c_black, gradalpha, gradalpha, 0, 0)
	
	scrollleft = max(0, recent_list_amount_display * itemheight - hei - sb.value)
	gradalpha = .25 * percent(scrollleft, 0, 25)
	draw_gradient(xx, yy + hei - 16, wid, 16, c_black, 0, 0, gradalpha, gradalpha)
}
