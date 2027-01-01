/// @desc Returns whether updating only the camera and its parents is enough to find its view at another marker.
/// If anything else could affect the view, the full project must be animated instead.
/// @arg camera
/// @arg marker
/// @arg checkactive

function render_camera_only(cam, marker, checkactive)
{
	// Test overrides replace the animated camera values
	if (test_project != "")
		for (var i = 0; i < array_length(app.test_camera_settings); i++)
			if (app.test_camera_settings[i, 0] <= e_value.CAM_ROTATE_ANGLE_Z)
				return false

	// Cameras on paths or body parts are moved by other timelines
	for (var tl = cam; tl != null && tl != app; tl = tl.parent)
	{
		if (tl.type = e_tl_type.MODEL_PART || tl.part_of != null ||
			tl.value[e_value.PATH_OBJ] != null || tl_value_changes(tl, e_value.PATH_OBJ, marker))
			return false
	}

	// Another camera becoming active or camera shake changing also affects the view
	with (obj_timeline)
	{
		var isshake = (type = e_tl_type.CAMERA_EFFECT && camera_effect_type = e_cam_fx.SHAKE);
		if (!isshake && (!checkactive || type != e_tl_type.CAMERA))
			continue

		if (isshake && animated && ds_list_size(keyframe_list) > 1)
			return false

		for (var visibletl = id; visibletl != null && visibletl != app; visibletl = visibletl.parent)
			if (tl_value_changes(visibletl, e_value.VISIBLE, marker))
				return false
	}

	return true
}
