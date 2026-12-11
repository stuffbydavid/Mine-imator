function action_setting_separate_tool_modes(enabled)
{
	setting_separate_tool_modes = enabled
	
	if (!setting_tool_scale && !setting_tool_transform)
	{
		action_tools_disable_all()
		setting_tool_select = setting_separate_tool_modes

		if (!enabled)
			app_update_view_tools(tl_edit_amount = 0)
	}

	view_changed()
}
