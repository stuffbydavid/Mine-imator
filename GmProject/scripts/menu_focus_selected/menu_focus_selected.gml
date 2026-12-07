/// @desc Sets the scrollbar position to show the selected value.

function menu_focus_selected()
{
	for (var m = 0; m < menu_amount; m++)
	{
		if (menu_value = menu_list.item[|m].value)
		{
			var yy = m * menu_item_h;
			if (yy < menu_scroll_vertical.value || yy + menu_item_h > menu_scroll_vertical.value + menu_show_amount * menu_item_h)
			{
				menu_scroll_vertical.value = clamp(m - floor(menu_show_amount / 2), 0, max(0, menu_amount - menu_show_amount)) * menu_item_h
				menu_scroll_vertical.value_goal = menu_scroll_vertical.value
			}
			break
		}
	}
}
