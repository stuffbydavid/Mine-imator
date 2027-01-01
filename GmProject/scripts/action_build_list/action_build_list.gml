/// @desc Changes the build list while search temporarily displays all assets.

function action_build_list(name)
{
	var picker = build_tool.build_picker;
	if (name != "all" && !ds_map_exists(picker.build_lists, name))
		return 0

	picker.build_list = name
	picker.scroll.value = 0
	picker.scroll.value_goal = 0
	picker.view_value = null
	picker.center_on_draw = true
	
	sortlist_update(picker)
}
