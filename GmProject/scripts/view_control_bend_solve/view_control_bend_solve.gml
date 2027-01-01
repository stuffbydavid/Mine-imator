/// @desc Solves endpoint IK using rotation and one bend axis while keeping other bend axes unchanged.
/// @arg part
/// @arg goal
/// @arg state
/// @arg bend
/// @arg localmatrix
/// @arg pivot
/// @arg bendaxis

function view_control_bend_solve(part, goal, state, bend, localmat, pivot, bendaxis)
{
	var minimum, maximum, best, besterror;
	minimum = part.bend_direction_min[bendaxis] - bend[bendaxis]
	maximum = part.bend_direction_max[bendaxis] - bend[bendaxis]
	state[W] = clamp(state[W], minimum, maximum)
	best = vec4(state[X], state[Y], state[Z], state[W])
	besterror = -1

	// A damped endpoint solve also handles nonuniform scale and existing bending
	for (var iteration = 0; iteration < 32; iteration++)
	{
		var points, steps, gradients, difference, errorlength;
		points = []
		steps = [ 0, 0, 0, 0 ]

		// Symmetric samples avoid false rotation gradients beyond the reachable range
		for (var sample = 0; sample < 9; sample++)
		{
			var values, point, bendvalues;
			values = vec4(state[X], state[Y], state[Z], state[W])
			if (sample > 0)
			{
				var sampleaxis, step;
				sampleaxis = (sample - 1) mod 4
				step = .1
				if (sample > 4)
					step = -.1
				
				values[sampleaxis] += step
				values[W] = clamp(values[W], minimum, maximum)
				
				steps[sampleaxis] += abs(values[sampleaxis] - state[sampleaxis])
			}

			bendvalues = point3D_copy(bend)
			bendvalues[bendaxis] += values[W]
			point = model_part_get_bend_end(part, bendvalues)
			point = vec3_mul_matrix(vec3_sub(point, pivot), localmat)
			points[sample] = vec3_mul_matrix(point, matrix_create(vec3(0), vec3(values[X], values[Y], values[Z]), vec3(1)))
		}

		difference = vec3_sub(goal, points[0])
		errorlength = vec3_dot(difference, difference)
		
		if (besterror < 0 || errorlength < besterror)
		{
			besterror = errorlength
			best = vec4(state[X], state[Y], state[Z], state[W])
		}
		
		if (errorlength < .000001)
			break

		// Leave a straight or fully folded singularity before solving the target
		if (iteration = 0 && abs(sin(degtorad(state[W] + bend[bendaxis]))) < .000001 &&
			(vec3_length(goal) < vec3_length(points[0]) || vec3_length(points[0]) < .001))
		{
			var seed = clamp(state[W] + 5, minimum, maximum);
			if (seed = state[W])
				seed = clamp(state[W] - 5, minimum, maximum)
			
			if (seed != state[W])
			{
				state[W] = seed
				continue
			}
		}

		gradients = []
		for (var i = 0; i < 4; i++)
		{
			gradients[i] = vec3(0)
			if (abs(steps[i]) > .000001)
				gradients[i] = vec3_mul(vec3_sub(points[i + 1], points[i + 5]), 1 / steps[i])
		}

		// Solve the three-dimensional target difference without introducing a twist constraint
		var normal, damping, correction, changes, largest;
		normal = matrix_copy(MAT_IDENTITY)
		damping = max(.000001, vec3_dot(points[0], points[0]) * .000001)
		
		for (var row = X; row <= Z; row++)
		for (var column = X; column <= Z; column++)
		{
			normal[row * 4 + column] = 0
			for (var i = 0; i < 4; i++)
				normal[row * 4 + column] += gradients[i][row] * gradients[i][column]
			if (row = column)
				normal[row * 4 + column] += damping
		}
		
		correction = vec3_mul_matrix(difference, matrix_inverse_ext(normal))
		changes = vec4(0)
		largest = 0
		
		for (var i = 0; i < 4; i++)
		{
			changes[i] = vec3_dot(gradients[i], correction)
			largest = max(largest, abs(changes[i]))
		}
		
		if (largest < .00001)
			break
		
		for (var i = 0; i < 4; i++)
			state[i] += changes[i] * min(1, 15 / largest)
		
		state[W] = clamp(state[W], minimum, maximum)
	}

	return best
}
