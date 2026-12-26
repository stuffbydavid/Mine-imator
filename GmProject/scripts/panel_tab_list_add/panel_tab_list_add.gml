/// @arg panel
/// @arg position
/// @arg tab
/// @arg [restore]

function panel_tab_list_add(panel, pos, tab, restore = false)
{
	if (!restore)
	{
		// Keep the order of hidden tabs when adding or moving a visible tab
		var anchor, oldpanel, order;
		anchor = pos < panel.tab_list_amount ? panel.tab_list[pos] : null
		oldpanel = tab.panel
		
		if (oldpanel != null && oldpanel != panel)
		{
			var oldorder = [];

			for (var i = 0; i < array_length(oldpanel.tab_order); i++)
			{
				if (oldpanel.tab_order[i] != tab)
					array_push(oldorder, oldpanel.tab_order[i])
			}

			oldpanel.tab_order = oldorder
		}

		order = []
		for (var i = 0; i < array_length(panel.tab_order); i++)
		{
			var entry = panel.tab_order[i];

			if (entry = tab)
				continue
			
			if (entry = anchor)
				array_push(order, tab)
			
			array_push(order, entry)
		}

		if (anchor = null)
			array_push(order, tab)
		
		panel.tab_order = order
	}

	// Push up
	for (var t = panel.tab_list_amount; t > pos; t--)
		panel.tab_list[t] = panel.tab_list[t - 1]
	
	// Insert
	panel.tab_list[pos] = tab
	panel.tab_list_amount++
	tab.panel = panel
	tab.panel_last = panel
	
	// Select
	panel.tab_selected = pos
}
