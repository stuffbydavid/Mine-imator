/// @desc Selects a view tool and remembers manual choices for the selected timelines.

function action_view_tool(tool)
{
	if (tool = e_view_tool.PLACE)
		return action_tl_place()

	if (!setting_tool_select && !setting_tool_scale && !setting_tool_transform)
	{
		view_tool_move = setting_tool_move
		view_tool_rotate = setting_tool_rotate
		view_tool_bend = setting_tool_bend
	}

	var enabled;
	switch (tool)
	{
		case e_view_tool.SELECT:
		{
			action_tools_disable_all()
			setting_tool_select = setting_separate_tool_modes
			break
		}

		case e_view_tool.SCALE:
		{
			if (setting_tool_scale && !setting_separate_tool_modes)
			{
				setting_tool_scale = false
				app_update_view_tools(true)
			}
			else
			{
				action_tools_disable_all()
				setting_tool_scale = true
			}
			
			break
		}

		case e_view_tool.TRANSFORM:
		{
			if (setting_tool_transform && !setting_separate_tool_modes)
			{
				setting_tool_transform = false
				app_update_view_tools(true)
			}
			else
			{
				action_tools_disable_all()
				setting_tool_transform = true
			}
			
			break
		}

		default:
		{
			switch (tool)
			{
				case e_view_tool.MOVE:   enabled = !setting_tool_move; break
				case e_view_tool.ROTATE: enabled = !setting_tool_rotate; break
				case e_view_tool.BEND:   enabled = !setting_tool_bend; break
			}

			if (setting_separate_tool_modes)
			{
				action_tools_disable_all()
				enabled = true
			}
			else if (setting_tool_scale || setting_tool_transform)
			{
				setting_tool_scale = false
				setting_tool_transform = false
				app_update_view_tools()
				enabled = true
			}

			setting_tool_select = false
			setting_tool_scale = false
			setting_tool_transform = false
			
			switch (tool)
			{
				case e_view_tool.MOVE:   setting_tool_move = enabled; break
				case e_view_tool.ROTATE: setting_tool_rotate = enabled; break
				case e_view_tool.BEND:   setting_tool_bend = enabled; break
			}
			
			break
		}
	}

	// Overrides leave each timeline's individual tool choices intact
	with (obj_timeline)
	{
		if (!selected)
			continue

		switch (tool)
		{
			case e_view_tool.SELECT:
			{
				show_tool_position = false
				show_tool_rotation = false
				show_tool_bend = false
				break
			}

			case e_view_tool.MOVE:   show_tool_position = enabled; break
			case e_view_tool.ROTATE: show_tool_rotation = enabled; break
			case e_view_tool.BEND:   show_tool_bend = enabled; break
		}
	}

	view_changed()
}
