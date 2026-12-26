function tab_show(tab, raise = false)
{
	var panel = tab.panel;
	
	if (!tab.show)
	{
		var pos, restore;
		pos = 0
		restore = false

		for (var i = 0; i < array_length(panel.tab_order); i++)
		{
			var entry = panel.tab_order[i];
			
			if (entry = tab)
			{
				restore = true
				break
			}
			
			if (pos < panel.tab_list_amount && panel.tab_list[pos] = entry)
				pos++
		}

		panel_tab_list_add(panel, restore ? pos : 0, tab, restore)
		tab.show = true
	}
	
	if (raise)
	{
		for (var i = 0; i < tab.panel.tab_list_amount; i++)
		{
			if (tab.panel.tab_list[i] = tab)
			{
				tab.panel.tab_selected = i
				break
			}
		}
	}
}
