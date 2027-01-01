function action_tl_frame_normal_strength(value, add)
{
	tl_value_set_start(action_tl_frame_normal_strength, true)
	tl_value_set(e_value.NORMAL_STRENGTH, value / 100, add)
	tl_value_set_done()
}