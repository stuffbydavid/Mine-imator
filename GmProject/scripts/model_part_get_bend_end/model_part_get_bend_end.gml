/// @desc Returns the posed local endpoint on the bent side of a model part.

function model_part_get_bend_end(part, bend)
{
	var axis, dir, point, offset, weight, bendsize;
	switch (part.bend_part)
	{
		case e_part.RIGHT: axis = X; dir = 1; break
		case e_part.LEFT: axis = X; dir = -1; break
		case e_part.FRONT: axis = Y; dir = 1; break
		case e_part.BACK: axis = Y; dir = -1; break
		case e_part.UPPER: axis = Z; dir = 1; break
		case e_part.LOWER: axis = Z; dir = -1; break
		default: return vec3(0)
	}

	point = vec3(0)
	offset = part.bend_end_offset * abs(part.scale[axis])
	if (offset <= 0)
	{
		point = vec3_mul(vec3_add(part.bounds_start, part.bounds_end), .5)
		if (dir > 0)
			offset = part.bounds_end[axis] - part.bend_offset
		else
			offset = part.bend_offset - part.bounds_start[axis]
	}
	
	point[axis] = dir * max(0, offset)

	// Match the renderer's default bend width for short parts
	bendsize = part.bend_size
	if (bendsize = null)
		bendsize = (app.project_bend_style = "realistic" ? 4 : 1)
	
	weight = 1
	if (bendsize > 0)
		weight = clamp(.5 + offset / bendsize, 0, 1)

	for (var i = X; i <= Z; i++)
		bend[i] = clamp(bend[i], part.bend_direction_min[i], part.bend_direction_max[i])

	return point3D_mul_matrix(point, model_part_get_bend_matrix(part, model_shape_get_bend(bend, weight), vec3(0)))
}
