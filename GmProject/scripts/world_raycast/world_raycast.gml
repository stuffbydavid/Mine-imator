/// CppSeparate ArrType world_raycast(IntType, VecType, VecType, RealType, BoolType, BoolType)
/// @desc Intersects world triangles without sampling textures or alpha.
/// @arg view
/// @arg origin
/// @arg direction
/// @arg distance
/// @arg placing
/// @arg build

function world_raycast(view, origin, dir, distance, placing, build)
{
	return [ false, distance, vec3_add(origin, vec3_mul(dir, distance)), vec3(0), -1, 0, null, null ]
}
