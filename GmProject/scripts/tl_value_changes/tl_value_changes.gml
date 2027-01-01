/// @desc Returns whether a timeline value differs in any keyframe used between the current marker and another.
/// @arg timeline
/// @arg valueid
/// @arg marker

function tl_value_changes(tl, vid, marker)
{
	var kflist, first, last;
	kflist = tl.keyframe_list
	first = 0
	last = ds_list_size(kflist) - 1

	if (!tl.animated || last < 1)
		return false

	// Seamless loops can continue from any keyframe in the region
	if (!app.timeline_seamless_repeat)
	{
		first = max(tl_keyframe_index_after(kflist, min(app.timeline_marker, marker)) - 1, 0)
		last = max(tl_keyframe_index_after(kflist, max(app.timeline_marker, marker)) - 1, 0)
	}

	for (var i = first + 1; i <= last; i++)
		if (kflist[|i].value[vid] != kflist[|first].value[vid])
			return true

	return false
}
