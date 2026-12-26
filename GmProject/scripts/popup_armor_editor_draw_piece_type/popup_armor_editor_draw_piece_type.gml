function popup_armor_editor_draw_piece_type(piece, pieceid)
{
	var statelen, wid, type;
	statelen = array_length(popup_current.armor_edit_preview.model_state)
	wid = dw
	type = ""
	
	for (var i = 0; i < statelen; i += 2)
	{
		var state, model;
		state = popup_current.armor_edit_preview.model_state[i]
		model = mc_assets.model_name_map[?"armor"]
		
		if (state != piece)
			continue
		
		menu_model_current = model
		menu_model_state_current = model.states_map[?state]
		type = popup_current.armor_edit_preview.model_state[i + 1]
		
		// Room for color button
		if (type = "leather")
		{
			wid -= (28 + 8)
			
			if (draw_button_color("armor_editor/dye" + piece, dx + dw - 24, dy, 24, popup_current.armor_edit_preview.armor_array[pieceid + 1], minecraft_get_color("other:leather"), false, action_armor_editor))
			{
				menu_armor_piece = pieceid
				menu_armor_piece_data = 1
			}
		}
		
		draw_button_menu(state, e_menu.LIST, dx, dy, wid, 24, type, minecraft_asset_get_name("model/state/value", type), action_armor_editor, false, null, null, "", c_white, 1, content_capwid)
	}
	
	menu_model_current = null
	
	return type
}
