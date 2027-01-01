/// @desc Restores the selected timelines' view tools without replacing an active override.

function app_update_view_tools(reset = false)
{
	var move, rotate, bend;
	move = false
	rotate = false
	bend = false

	with (obj_timeline)
	{
		if (!selected)
		{
			show_tool_selected = false
			continue
		}

		// Keep tool choices when keyframe selection reselects the same timeline
		if (reset || !show_tool_selected)
		{
			if (type = e_tl_type.MODEL_PART && part_of != null && model_part != null)
				show_tool_position = (show_tool_position || model_part.show_position)
			else
				show_tool_position = true

			show_tool_rotation = (show_tool_rotation || value_type[e_value_type.TRANSFORM_ROT])
			show_tool_bend = (show_tool_bend || value_type[e_value_type.TRANSFORM_BEND])
		}
		
		show_tool_selected = true

		move = (move || (show_tool_position && value_type[e_value_type.TRANSFORM_POS]))
		rotate = (rotate || (show_tool_rotation && value_type[e_value_type.TRANSFORM_ROT]))
		bend = (bend || (show_tool_bend && value_type[e_value_type.TRANSFORM_BEND]))
	}

	if (setting_tool_scale || setting_tool_transform || (setting_separate_tool_modes && !reset))
		return 0

	if (tl_edit_amount = 0)
	{
		if (!reset)
			return 0

		move = view_tool_move
		rotate = view_tool_rotate
		bend = view_tool_bend
	}

	if (setting_separate_tool_modes)
	{
		setting_tool_select = !(move || rotate || bend)
		setting_tool_move = move
		setting_tool_rotate = (!move && rotate)
		setting_tool_bend = (!move && !rotate && bend)
		
		return 0
	}

	setting_tool_select = false
	setting_tool_move = move
	setting_tool_rotate = rotate
	setting_tool_bend = bend
}
