/// @desc Shows Auto until the first keyframe is added. The stored default stays Linear, since saved keyframes rely on it.

function tl_update_values_transition()
{
	if (ds_list_size(keyframe_list) = 0 && type != e_tl_type.AUDIO_TRACK && value[e_value.TRANSITION] = value_default[e_value.TRANSITION])
		value[e_value.TRANSITION] = "auto"
}
