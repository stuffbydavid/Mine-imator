/// @desc Executed upon the creation of a scrollbar.

function scrollbar_event_create()
{
	snap_value = 0 // Amount of pixels to snap to
	wheel_speed = 120
	wheel_delta = 0 // Extra wheel steps for this frame, set by the owner before drawing
	
	value = 0
	value_goal = 0
	value_ease = true
	
	press = 0
	needed = false
	atend = false
	zoomable = false
	
	mouseon = false
	mousenear = new value_animation()
}
