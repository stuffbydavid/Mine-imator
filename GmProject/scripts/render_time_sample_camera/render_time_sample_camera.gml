/// @desc Updates only a camera and its parents for the current marker, without changing the rest of the scene.
/// @arg camera

function render_time_sample_camera(cam)
{
	var tllist = [];
	for (var tl = cam; tl != null && tl != app; tl = tl.parent)
		array_push(tllist, tl)

	// Parents must be updated first
	for (var i = array_length(tllist) - 1; i >= 0; i--)
	{
		with (tllist[i])
		{
			var updateflags = update_value_flags;
			tl_update_values(true)
			tl_update_transform(false, false, false)
			update_value_flags = updateflags
		}
	}

	render_update_camera()
}
