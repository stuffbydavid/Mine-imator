function action_tl_frame_cam_fx_shutter_angle(value, add)
{
	tl_value_set_start(action_tl_frame_cam_fx_shutter_angle, true)
	tl_value_set(e_value.CAM_FX_SHUTTER_ANGLE, value, add)
	tl_value_set_done()
}
