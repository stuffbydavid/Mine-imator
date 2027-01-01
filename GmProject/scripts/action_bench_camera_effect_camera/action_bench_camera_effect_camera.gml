/// @desc Selects a camera for new effects, defaulting to the active camera.
/// @arg [camera]

function action_bench_camera_effect_camera(cam = null)
{
	if (cam = null)
		cam = app.timeline_camera
	
	if (cam = null)
		cam = app

	app.bench_settings.camera_effect_camera = cam
}
