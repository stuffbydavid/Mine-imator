/// @arg reducedvalue
/// @arg normalvalue

function test_reduced_motion(a, b)
{
	if (app.setting_reduced_motion)
		return a
	return b
}
