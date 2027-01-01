/// CppSeparate RealType mouse_wheel_delta_y()
/// @desc Returns the vertical mouse wheel/trackpad movement this frame in wheel steps, positive is down.

function mouse_wheel_delta_y()
{
	return mouse_wheel_down() - mouse_wheel_up()
}
