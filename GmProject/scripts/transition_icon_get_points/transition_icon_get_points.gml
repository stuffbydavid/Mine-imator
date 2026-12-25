/// @desc Returns the points of a transition's icon, from [0, 0] to [1, 1].
/// @arg transition
/// @arg amount

function transition_icon_get_points(transition, amount)
{
	if (transition = "linear")
		return [ [ 0, 0 ], [ 1, 1 ] ]
	
	if (transition = "instant")
		return [ [ 0, 0 ], [ 1, 0 ], [ 1, 1 ] ]
	
	var points = [];
	for (var i = 0; i <= amount; i++)
	{
		var xx = i / amount;
		if (transition = "bezier")
			array_push(points, bezier_curve_cubic([ 0, 0 ], [ 0.62, 0 ], [ 0.38, 1 ], [ 1, 1 ], xx))
		else
			array_push(points, [ xx, transition_icon_ease(transition, xx) ])
	}
	
	return points
}
