/// @desc Sets or cycles the transformation space.

function action_view_transform_space(space = null)
{
	if (space = null)
		space = (app.transform_space + 1) mod e_transform_space.amount

	app.transform_space = space
	view_changed()
}
