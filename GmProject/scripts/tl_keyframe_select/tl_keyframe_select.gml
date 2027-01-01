/// @arg keyframe
/// @arg [recursive]

function tl_keyframe_select(kf, recursive = true)
{
	if (kf.selected)
		return 0
	
	kf.selected = true
	
	with (kf.timeline)
	{
		keyframe_select = kf
		keyframe_select_amount++

		// Restoring a keyframe should preserve the selection of its children
		if (recursive)
			tl_update_recursive_select()

		tl_select()
	}
}
