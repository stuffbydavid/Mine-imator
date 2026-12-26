/// @desc Returns the ease shown in icons, where elastic and bounce have fewer and larger swings to be readable.
/// @arg transition
/// @arg x
/// @arg [half]

function transition_icon_ease(transition, xx, half = false)
{
	var elastic = string_contains(transition, "elastic");
	if (xx <= 0 || xx >= 1 || (!elastic && !string_contains(transition, "bounce")))
		return ease(transition, xx)
	
	// Mirror the ease out
	var easeout = (elastic ? "easeoutelastic" : "easeoutbounce");
	if (string_contains(transition, "easeinout"))
	{
		if (xx < 0.5)
			return 0.5 - 0.5 * transition_icon_ease(easeout, 1 - xx * 2, true)
		
		return 0.5 + 0.5 * transition_icon_ease(easeout, xx * 2 - 1, true)
	}
	
	if (string_contains(transition, "easein"))
		return 1 - transition_icon_ease(easeout, 1 - xx)
	
	if (elastic)
	{
		if (half)
			return 1 - power(2, -6 * xx) * cos(xx * 2 * pi / 0.7)
		
		return 1 - power(2, -7 * xx) * cos(xx * 2 * pi / 0.45)
	}
	
	// Fall, followed by one or two bounces
	var fall, bounce;
	fall = (half ? 0.55 : 0.42)
	bounce = (half ? 1 : 0.78)
	
	if (xx < fall)
		return power(xx / fall, 2)
	
	if (xx < bounce)
		return 1 - (half ? 0.45 : 0.33) * (1 - power((xx - fall) / (bounce - fall) * 2 - 1, 2))
	
	return 1 - 0.14 * (1 - power((xx - bounce) / (1 - bounce) * 2 - 1, 2))
}
