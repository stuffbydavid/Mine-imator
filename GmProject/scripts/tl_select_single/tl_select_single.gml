/// @desc Deselects all but the given timeline.

function tl_select_single()
{
	// Deselect all other timelines
	with (obj_timeline)
	{
		if (id = other.id)
			continue
		
		selected = false
		keyframe_select = null
		keyframe_select_amount = 0
		parent_is_selected = false
	}
	
	// Deselect all other keyframes
	with (obj_keyframe)
	{
		if (self.timeline = other.id)
			continue
		
		selected = false
	}
	
	obj_edit = (has_temp || type = e_tl_type.MODEL_PART) ? temp : id
	
	tl_edit_amount = 1
	tl_edit = id
	tl_focus = id
	
	selected = true
	tl_update_parent_is_selected()
	
	view_changed()
}
