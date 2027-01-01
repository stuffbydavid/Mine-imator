/// @desc Returns the busy state held by an open popup or workbench.

function window_busy_base()
{
	if (popup_current != null && popup_current.block)
		return "popup/" + popup_current.name
	
	if (window_state = "" && bench_show_ani > 0 && bench_show_ani_type != "hide")
		return "bench"
	
	return ""
}
