/// @desc Returns the deformation matrix for a GPU-bent vertex's encoded weight.
/// CppGen real vertexweight
/// CppGen vec vertexbend
/// CppGen vec vertexminimum
/// CppGen vec vertexmaximum
/// CppGen vec vertexdir
/// CppGen real vertexkind
/// CppGen int vertexaxis
/// @arg vertexweight
/// @arg vertexbend
/// @arg vertexminimum
/// @arg vertexmaximum
/// @arg vertexdirection
/// @arg vertexkind
/// @arg vertexaxis

function vbuffer_get_bend_matrix(vertexweight, vertexbend, vertexminimum, vertexmaximum, vertexdir, vertexkind, vertexaxis)
{
	var start, sharp, eased, angle, scale;
	start = (vertexweight < 0)
	sharp = (vertexaxis >= 0)
	if (start)
		vertexweight = -1 - vertexweight
	
	if (sharp && vertexkind > 2.5 && abs(vertexweight - .5) > .001)
		vertexweight = floor(vertexweight + .5)

	// Match the shader's segment angles and limits
	eased = ease("easeinoutquint", vertexweight)
	if (sharp && (vertexkind > 2.5 || (vertexkind < 1.5 && !start)))
		eased = vertexweight

	angle = vec3_mul(vertexbend, vec3(eased, eased, vertexweight))
	for (var i = X; i <= Z; i++)
	{
		if (angle[i] != 0)
			angle[i] = clamp(angle[i], vertexminimum[i], vertexmaximum[i])
		
		angle[i] *= vertexdir[i]
	}

	// Preserve joint pinching and the block mesh overlap correction
	scale = vec3(1)
	if (sharp && vertexweight > 0 && vertexweight < 1 && (vertexkind < 1.5 || vertexkind > 2.5 || start))
	{
		var pinchangle, pinch;
		pinchangle = abs(vertexbend[vertexaxis])
		if (pinchangle > 90)
			pinchangle = 180 - pinchangle

		pinch = min(vertexweight, 1 - vertexweight) * 2 * clamp(pinchangle / 90, 0, 1)
		pinch = pinch * pinch * pinch / 2.5
		
		for (var i = X; i <= Z; i++)
			if (i != vertexaxis)
				scale[i] += pinch
	}
	
	if (vertexkind > 2.5 || (vertexkind < 1.5 && !start))
		scale = vec3_add(scale, vec3(vertexweight * .005))

	return matrix_create(vec3(0), angle, scale)
}
