/// @desc Updates matrixes and positions.
/// CppGen vec posebend
/// CppGen int updateflags
/// CppGen int childflags

function tl_update_matrix(usepaths = false, updateik = true, updatepose = false)
{
	var tlamount, matrixchanged, viewupdate, worldupdate, start, matrix_update_root;
	tlamount = ds_list_size(app.project_timeline_list)
	matrixchanged = false
	viewupdate = false
	worldupdate = false
	matrix_update_root = (ds_list_size(app.project_matrix_update_stack) = 0)

	if (matrix_update_root)
		with (obj_timeline)
			if (value[e_value.POS_TARGET] != null || value[e_value.ROT_TARGET] != null || value[e_value.SCALE_TARGET] != null || value[e_value.COPY_BEND_TARGET] != null)
				update_matrix = true
	
	if (object_index = obj_timeline)
		start = ds_list_find_index(app.project_timeline_list, id)
	else
		start = 0
	
	if (start = -1)
		return 0
	
	for (var i = start; i < tlamount; i++)
	{
		var curtl = app.project_timeline_list[|i];
		if (ds_list_find_index(app.project_matrix_update_stack, curtl) >= 0)
			continue
		
		// Re-evaluate followers along their path when they or their path changed
		if (usepaths && curtl.path_follow_update)
		{
			curtl.path_follow_update = false
			curtl.update_value_flags = curtl.update_value_flags | e_tl_update.TRANSFORM
		}
		
		// Update children
		if (updateik && !updatepose && (curtl.type = e_tl_type.CHARACTER || curtl.type = e_tl_type.EQUIPMENT || curtl.type = e_tl_type.SPECIAL_BLOCK || curtl.type = e_tl_type.MODEL))
			for (var t = 0; t < ds_list_size(curtl.tree_list); t++)
				if (curtl.tree_list[|t].inherit_pose)
					array_push(app.project_inherit_pose_array, curtl.tree_list[|t])

		if (!curtl.update_matrix && curtl.update_value_flags = 0)
			continue
		
		// Delay timeline update if we inherit pose
		if (updateik && !updatepose && (array_length(app.project_inherit_pose_array) > 0) && array_contains(app.project_inherit_pose_array, curtl))
		{
			curtl.update_matrix = false
			continue
		}
		
		if (usepaths && (curtl.type = e_tl_type.PATH || curtl.type = e_tl_type.PATH_POINT))
		{
			curtl.update_matrix = false
			curtl.update_value_flags = 0
			continue
		}

		ds_list_add(app.project_matrix_update_stack, curtl)

		var constraint_targets = [ curtl.value[e_value.POS_TARGET], curtl.value[e_value.ROT_TARGET], curtl.value[e_value.SCALE_TARGET], curtl.value[e_value.COPY_BEND_TARGET] ];
		for (var c = 0; c < array_length(constraint_targets); c++)
		{
			var copy_target = constraint_targets[c];
			if (copy_target != null && instance_exists(copy_target) &&
				(copy_target.update_matrix || copy_target.update_value_flags != 0) &&
				!tl_copy_constraint_depends_on(copy_target, curtl))
				with (copy_target)
					tl_update_matrix(usepaths, false, updatepose)
		}
		
		with (curtl)
		{
			matrixchanged = true

			if (type = e_tl_type.TEXT && name = "")
				tl_update_display_name()

			// A camera used as a texture affects every view
			if (type = e_tl_type.CAMERA && cam_surf = null && !cam_surf_required)
			{
				with (obj_view)
				{
					if (surface_camera_last = other.id)
						update = true

					update_gizmos = true
				}
			}
			else
				viewupdate = true
			
			if (type_is_visible(type) && type != e_tl_type.CAMERA && !type_is_light(type))
				worldupdate = true
			
			var updateflags, transformupdate, appearanceupdate, bendupdate, hasik, posebend;
			updateflags = (update_matrix ? e_tl_update.ALL : update_value_flags)
			transformupdate = ((updateflags & e_tl_update.TRANSFORM) != 0)
			appearanceupdate = ((updateflags & e_tl_update.APPEARANCE) != 0)
			hasik = (array_length(part_joints_matrix) > 0 && value[e_value.IK_TARGET] != null)

			if (hasik && (updateflags & e_tl_update.BEND) != 0)
				transformupdate = true
			
			posebend = bend_pose_inherit
			
			if (transformupdate)
			{
				posebend = tl_update_transform(usepaths, updatepose, hasik)
				var copytransform = false;

				// Copy rotation
				var rot_target = value[e_value.ROT_TARGET];
				if (rot_target != null && instance_exists(rot_target) && value[e_value.COPY_ROT_BLEND] > 0 && !tl_copy_constraint_depends_on(rot_target, id))
				{
					var currentrot, targetrot, offsetrot, copyrotscale, copyrotpos;
					currentrot = matrix_rotation_global(matrix)
					targetrot = matrix_copy(rot_target.matrix)
					matrix_remove_scale(targetrot)

					if (value[e_value.COPY_ROT_BEND] && rot_target.type = e_tl_type.MODEL_PART && rot_target.model_part != null && rot_target.model_part.bend_part != null)
					{
						var targetbend = vec3(rot_target.value_inherit[e_value.BEND_ANGLE_X], rot_target.value_inherit[e_value.BEND_ANGLE_Y], rot_target.value_inherit[e_value.BEND_ANGLE_Z]);
						targetrot = matrix_multiply(model_part_get_bend_matrix(rot_target.model_part, targetbend, point3D(0), vec3(1)), targetrot)
					}

					targetrot = matrix_rotation_global(matrix_multiply(matrix_create(vec3(0), vec3(value[e_value.COPY_ROT_OFFSET_X], value[e_value.COPY_ROT_OFFSET_Y], value[e_value.COPY_ROT_OFFSET_Z]), vec3(1)), targetrot))
					for (var axis = X; axis <= Z; axis++)
						if (!value[e_value.COPY_ROT_X + axis])
							targetrot[axis] = currentrot[axis]
					offsetrot = point_lerp(currentrot, targetrot, value[e_value.COPY_ROT_BLEND])
					copyrotscale = vec3(value[e_value.SCA_X], value[e_value.SCA_Y], value[e_value.SCA_Z])
					if (inherit_scale)
					{
						copyrotscale = vec3_mul(copyrotscale, transform_pose_scale)
						var tl = id;
						while (true)
						{
							var par = tl.parent;
							if (!tl.inherit_scale || par = app)
								break
							copyrotscale = vec3_mul(copyrotscale, vec3(par.value[e_value.SCA_X], par.value[e_value.SCA_Y], par.value[e_value.SCA_Z]))
							copyrotscale = vec3_mul(copyrotscale, par.transform_pose_scale)
							tl = par
						}
					}
					copyrotpos = matrix_position(matrix)
					matrix = matrix_multiply(matrix_create(vec3(0), vec3(0), copyrotscale), matrix_create(vec3(0), offsetrot, vec3(1)))
					matrix = matrix_multiply(matrix, matrix_create(copyrotpos, vec3(0), vec3(1)))
					matrix_rotation = matrix_create(vec3(0), offsetrot, vec3(1))
					copytransform = true
				}

				// Copy position
				var pos_target = value[e_value.POS_TARGET];
				if (pos_target != null && instance_exists(pos_target) && value[e_value.COPY_POS_BLEND] > 0 && !tl_copy_constraint_depends_on(pos_target, id))
				{
					var targetposmat = matrix_copy(pos_target.matrix);
					if (value[e_value.COPY_POS_BEND] && pos_target.type = e_tl_type.MODEL_PART && pos_target.model_part != null && pos_target.model_part.bend_part != null)
					{
						var targetbend = vec3(pos_target.value_inherit[e_value.BEND_ANGLE_X], pos_target.value_inherit[e_value.BEND_ANGLE_Y], pos_target.value_inherit[e_value.BEND_ANGLE_Z]);
						targetposmat = matrix_multiply(model_part_get_bend_matrix(pos_target.model_part, targetbend, point3D(0), vec3(1)), targetposmat)
					}

					if (value[e_value.COPY_POS_CHILD])
					{
						var localoffset = vec3(value[e_value.POS_X] + value[e_value.COPY_POS_OFFSET_X], value[e_value.POS_Y] + value[e_value.COPY_POS_OFFSET_Y], value[e_value.POS_Z] + value[e_value.COPY_POS_OFFSET_Z]);
						targetposmat = matrix_multiply(matrix_create(localoffset, vec3(0), vec3(1)), targetposmat)
					}

					for (var axis = X; axis <= Z; axis++)
						if (value[e_value.COPY_POS_X + axis])
						{
							var targetcoordinate = targetposmat[MAT_X + axis];
							if (!value[e_value.COPY_POS_CHILD])
								targetcoordinate += value[e_value.POS_X + axis] + value[e_value.COPY_POS_OFFSET_X + axis]
							matrix[MAT_X + axis] = lerp(matrix[MAT_X + axis], targetcoordinate, value[e_value.COPY_POS_BLEND])
						}
					copytransform = true
				}

				// Copy scale
				var scale_target = value[e_value.SCALE_TARGET];
				if (scale_target != null && instance_exists(scale_target) && value[e_value.COPY_SCALE_BLEND] > 0 && !tl_copy_constraint_depends_on(scale_target, id))
				{
					var copiedscale = vec3(value[e_value.SCA_X], value[e_value.SCA_Y], value[e_value.SCA_Z]);
					for (var axis = X; axis <= Z; axis++)
						if (value[e_value.COPY_SCALE_X + axis])
							copiedscale[axis] = lerp(copiedscale[axis], scale_target.value[e_value.SCA_X + axis], value[e_value.COPY_SCALE_BLEND])
					var scale_ratio = vec3(1);
					for (var axis = X; axis <= Z; axis++)
					{
						var source_scale = value[e_value.SCA_X + axis];
						scale_ratio[axis] = (abs(source_scale) < 0.00001 ? copiedscale[axis] : copiedscale[axis] / source_scale)
					}
					matrix = matrix_multiply(matrix_create(vec3(0), vec3(0), scale_ratio), matrix)
					copytransform = true
				}
				
				if (copytransform)
				{
					world_pos = matrix_position(matrix)
					matrix_render = matrix_multiply(matrix_create(point3D_mul(rot_point_render, -1), vec3(0), vec3(1)), matrix)
				}

				if (bend_pose_inherit[X] != posebend[X] || bend_pose_inherit[Y] != posebend[Y] || bend_pose_inherit[Z] != posebend[Z])
				{
					bend_pose_inherit = posebend
					updateflags = updateflags | e_tl_update.BEND
				}

				if (type = e_tl_type.MODEL_PART)
					model_part_shape_render_matrix_part = null
			}
			
			bendupdate = ((updateflags & e_tl_update.BEND) != 0)
			
			if ((updateflags & e_tl_update.SCALE) != 0)
			{
				// Scale for position controls
				value_inherit[e_value.SCA_X] = 1
				value_inherit[e_value.SCA_Y] = 1
				value_inherit[e_value.SCA_Z] = 1
				
				var tl = id;
				while (1)
				{
					var par = tl.parent;
					if (par = app)
						break

					value_inherit[e_value.SCA_X] *= par.value[e_value.SCA_X]
					value_inherit[e_value.SCA_Y] *= par.value[e_value.SCA_Y]
					value_inherit[e_value.SCA_Z] *= par.value[e_value.SCA_Z]

					if (!par.inherit_scale)
						break
					
					tl = par
				}
			}
			
			// Inherit
			var lastalpha, lasttex, ikblend, tl
			lastalpha = value_inherit[e_value.ALPHA];
			lasttex = value_inherit[e_value.TEXTURE_OBJ]
			ikblend = value[e_value.IK_BLEND] * hasik
			
			if (appearanceupdate)
			{
				value_inherit[e_value.ALPHA] = value[e_value.ALPHA] // Multiplied
				value_inherit[e_value.RGB_ADD] = value[e_value.RGB_ADD] // Added
				value_inherit[e_value.RGB_SUB] = value[e_value.RGB_SUB] // Added
				value_inherit[e_value.RGB_MUL] = value[e_value.RGB_MUL] // Multiplied
				value_inherit[e_value.HSB_ADD] = value[e_value.HSB_ADD] // Added
				value_inherit[e_value.HSB_SUB] = value[e_value.HSB_SUB] // Added
				value_inherit[e_value.HSB_MUL] = value[e_value.HSB_MUL] // Multiplied
				value_inherit[e_value.MIX_COLOR] = value[e_value.MIX_COLOR] // Added
				value_inherit[e_value.GLOW_COLOR] = value[e_value.GLOW_COLOR] // Multiplied
				value_inherit[e_value.MIX_PERCENT] = value[e_value.MIX_PERCENT] // Added
				value_inherit[e_value.EMISSIVE] = value[e_value.EMISSIVE] // Added
				value_inherit[e_value.METALLIC] = value[e_value.METALLIC] // Added
				value_inherit[e_value.ROUGHNESS] = value[e_value.ROUGHNESS] // Added
				value_inherit[e_value.NORMAL_STRENGTH] = value[e_value.NORMAL_STRENGTH] // Added
				value_inherit[e_value.SUBSURFACE] = value[e_value.SUBSURFACE] // Added
				value_inherit[e_value.SUBSURFACE_RADIUS_RED] = value[e_value.SUBSURFACE_RADIUS_RED] // Multiplied
				value_inherit[e_value.SUBSURFACE_RADIUS_GREEN] = value[e_value.SUBSURFACE_RADIUS_GREEN] // Multiplied
				value_inherit[e_value.SUBSURFACE_RADIUS_BLUE] = value[e_value.SUBSURFACE_RADIUS_BLUE] // Multiplied
				value_inherit[e_value.SUBSURFACE_COLOR] = value[e_value.SUBSURFACE_COLOR] // Multiplied
				value_inherit[e_value.WIND_INFLUENCE] = value[e_value.WIND_INFLUENCE] // Multiplied
				value_inherit[e_value.VISIBLE] = value[e_value.VISIBLE]
				value_inherit[e_value.TEXTURE_OBJ] = value[e_value.TEXTURE_OBJ] // Overwritten
				value_inherit[e_value.TEXTURE_MATERIAL_OBJ] = value[e_value.TEXTURE_MATERIAL_OBJ] // Overwritten
				value_inherit[e_value.TEXTURE_NORMAL_OBJ] = value[e_value.TEXTURE_NORMAL_OBJ] // Overwritten
			}
			
			if (bendupdate)
			{
				value_inherit[e_value.BEND_ANGLE_X] = value[e_value.BEND_ANGLE_X] * (1 - ikblend) // Added
				value_inherit[e_value.BEND_ANGLE_Y] = value[e_value.BEND_ANGLE_Y] * (1 - ikblend) // Added
				value_inherit[e_value.BEND_ANGLE_Z] = value[e_value.BEND_ANGLE_Z] * (1 - ikblend) // Added
			}
			
			var inhalpha, inhcolor, inhglowcolor, inhvis, inhbend, inhtex, inhsurf, inhsubsurf;
			inhalpha = appearanceupdate
			inhcolor = appearanceupdate
			inhglowcolor = appearanceupdate
			inhvis = appearanceupdate
			inhbend = bendupdate
			inhtex = appearanceupdate
			inhsurf = appearanceupdate
			inhsubsurf = appearanceupdate

			if (bendupdate)
				for (var j = X; j <= Z; j++)
					value_inherit[e_value.BEND_ANGLE_X + j] += posebend[j]
			
			tl = id
			
			while (appearanceupdate || (inhbend && tl.inherit_bend))
			{
				var par = tl.parent;
				if (par = app)
					break
				
				if (appearanceupdate)
				{
					if (!tl.inherit_alpha)
						inhalpha = false

					if (!tl.inherit_color)
						inhcolor = false

					if (!tl.inherit_glow_color)
						inhglowcolor = false

					if (!tl.inherit_visibility)
						inhvis = false

					if (!tl.inherit_texture || tl.value[e_value.TEXTURE_OBJ] > 0)
						inhtex = false

					if (!tl.inherit_surface || tl.value[e_value.TEXTURE_MATERIAL_OBJ] > 0)
						inhsurf = false

					if (!tl.inherit_subsurface)
						inhsubsurf = false
				}
				
				if (!tl.inherit_bend)
					inhbend = false
				
				if (inhalpha)
					value_inherit[e_value.ALPHA] *= par.value[e_value.ALPHA]
				
				if (inhcolor)
				{
					if (par.value[e_value.RGB_ADD] != c_black)
						value_inherit[e_value.RGB_ADD] = color_add(value_inherit[e_value.RGB_ADD], par.value[e_value.RGB_ADD])
					
					if (par.value[e_value.RGB_SUB] != c_black)
						value_inherit[e_value.RGB_SUB] = color_add(value_inherit[e_value.RGB_SUB], par.value[e_value.RGB_SUB])
					
					if (par.value[e_value.RGB_MUL] != c_white)
						value_inherit[e_value.RGB_MUL] = color_multiply(value_inherit[e_value.RGB_MUL], par.value[e_value.RGB_MUL])
					
					if (par.value[e_value.HSB_ADD] != c_black)
						value_inherit[e_value.HSB_ADD] = color_add(value_inherit[e_value.HSB_ADD], par.value[e_value.HSB_ADD])
					
					if (par.value[e_value.HSB_SUB] != c_black)
						value_inherit[e_value.HSB_SUB] = color_add(value_inherit[e_value.HSB_SUB], par.value[e_value.HSB_SUB])
					
					if (par.value[e_value.HSB_MUL] != c_white)
						value_inherit[e_value.HSB_MUL] = color_multiply(value_inherit[e_value.HSB_MUL], par.value[e_value.HSB_MUL])
					
					if (par.value[e_value.MIX_COLOR] != c_black)
						value_inherit[e_value.MIX_COLOR] = color_add(value_inherit[e_value.MIX_COLOR], par.value[e_value.MIX_COLOR])
					
					value_inherit[e_value.MIX_PERCENT] = clamp(value_inherit[e_value.MIX_PERCENT] + par.value[e_value.MIX_PERCENT], 0, 1)
				}
				
				if (inhsurf)
				{
					value_inherit[e_value.TEXTURE_MATERIAL_OBJ] = par.value[e_value.TEXTURE_MATERIAL_OBJ]
					value_inherit[e_value.TEXTURE_NORMAL_OBJ] = par.value[e_value.TEXTURE_NORMAL_OBJ]
					value_inherit[e_value.NORMAL_STRENGTH] = par.value[e_value.NORMAL_STRENGTH]
					value_inherit[e_value.METALLIC] = clamp(value_inherit[e_value.METALLIC] + par.value[e_value.METALLIC], 0, 1)
					value_inherit[e_value.ROUGHNESS] = clamp(value_inherit[e_value.ROUGHNESS] * par.value[e_value.ROUGHNESS], 0, 1)
					value_inherit[e_value.EMISSIVE] = (value_inherit[e_value.EMISSIVE] + par.value[e_value.EMISSIVE])
				}
				
				if (inhsubsurf)
				{
					value_inherit[e_value.SUBSURFACE] = value_inherit[e_value.SUBSURFACE] + par.value[e_value.SUBSURFACE]
					value_inherit[e_value.SUBSURFACE_RADIUS_RED] = clamp(value_inherit[e_value.SUBSURFACE_RADIUS_RED] * par.value[e_value.SUBSURFACE_RADIUS_RED], 0, 1)
					value_inherit[e_value.SUBSURFACE_RADIUS_GREEN] = clamp(value_inherit[e_value.SUBSURFACE_RADIUS_GREEN] * par.value[e_value.SUBSURFACE_RADIUS_GREEN], 0, 1)
					value_inherit[e_value.SUBSURFACE_RADIUS_BLUE] = clamp(value_inherit[e_value.SUBSURFACE_RADIUS_BLUE] * par.value[e_value.SUBSURFACE_RADIUS_BLUE], 0, 1)
					
					if (par.value[e_value.SUBSURFACE_COLOR] != c_white)
						value_inherit[e_value.SUBSURFACE_COLOR] = color_multiply(value_inherit[e_value.SUBSURFACE_COLOR], par.value[e_value.SUBSURFACE_COLOR])
				}
				
				if (inhglowcolor && (par.value[e_value.GLOW_COLOR] != c_white))
					value_inherit[e_value.GLOW_COLOR] = color_multiply(value_inherit[e_value.GLOW_COLOR], par.value[e_value.GLOW_COLOR])
				
				if (inhvis)
					value_inherit[e_value.VISIBLE] *= par.value[e_value.VISIBLE]
				
				if (inhbend)
				{
					value_inherit[e_value.BEND_ANGLE_X] += par.value[e_value.BEND_ANGLE_X]
					value_inherit[e_value.BEND_ANGLE_Y] += par.value[e_value.BEND_ANGLE_Y]
					value_inherit[e_value.BEND_ANGLE_Z] += par.value[e_value.BEND_ANGLE_Z]
				}
				
				if (inhtex)
					value_inherit[e_value.TEXTURE_OBJ] = par.value[e_value.TEXTURE_OBJ]
				
				if (appearanceupdate)
					value_inherit[e_value.WIND_INFLUENCE] *= par.value[e_value.WIND_INFLUENCE]
				
				tl = par
			}
			
			if (appearanceupdate)
			{
				if (lastalpha != value_inherit[e_value.ALPHA])
					render_list_default_update = true

				colors_ext = (value_inherit[e_value.ALPHA] < 1 ||
							  value_inherit[e_value.RGB_ADD] - value_inherit[e_value.RGB_SUB] != c_black ||
							  value_inherit[e_value.HSB_ADD] - value_inherit[e_value.HSB_SUB] != c_black ||
							  value_inherit[e_value.HSB_MUL] < c_white ||
							  value_inherit[e_value.MIX_PERCENT] > 0 ||
							  part_mixing_shapes)
			}
			
			// Add bend angle from IK
			if (bendupdate && hasik)
				value_inherit[e_value.BEND_ANGLE_X] += part_joint_bend_angle * ikblend
			
			// Copy bend without changing the authored value
			var bend_target = value[e_value.COPY_BEND_TARGET];
			if (bendupdate && type = e_tl_type.MODEL_PART && bend_target != null && instance_exists(bend_target) && value[e_value.COPY_BEND_BLEND] > 0 && tl_copy_constraint_target_valid(id, bend_target, true))
			{
				for (var axis = X; axis <= Z; axis++)
					if (value[e_value.COPY_BEND_X + axis])
						value_inherit[e_value.BEND_ANGLE_X + axis] = lerp(value_inherit[e_value.BEND_ANGLE_X + axis], bend_target.value_inherit[e_value.BEND_ANGLE_X + axis], value[e_value.COPY_BEND_BLEND])
			}

			if ((appearanceupdate || bendupdate) && (value_inherit[e_value.ALPHA] * 1000) != 0)
			{
				// Update 3D planes if texture changed
				if (lasttex != value_inherit[e_value.TEXTURE_OBJ] && model_part != null && model_part.has_3d_plane)
					tl_update_model_shape()
				else
				// Update bend if angle changed
					tl_update_model_shape_bend()
			}
			
			// Update objects following this path
			if (transformupdate && type = e_tl_type.PATH)
			{
				for (var f = 0; f < array_length(app.project_use_path_tl_array); f++)
				{
					with (app.project_use_path_tl_array[f])
					{
						if (value[e_value.PATH_OBJ] = other.id)
							path_follow_update = true
					}
				}
			}
			
			// Followers evaluated without their path are evaluated again in the path pass
			if (!usepaths && value[e_value.PATH_OBJ] != null)
				path_follow_update = true
			
			// Update path
			if (transformupdate && type = e_tl_type.PATH_POINT && parent != app && parent.type = e_tl_type.PATH)
				parent.path_update = true
			
			// Forward categories in timeline order, retaining the full path for structural edits
			// Do not prune on effective parent values: clamping and texture precedence are order dependent
			var childflags = updateflags & e_tl_update.INHERITED;
			
			// Keep dependent children conservative, including bend locks and their descendants
			if (bendupdate)
				childflags = childflags | e_tl_update.TRANSFORM
			
			if (update_matrix || childflags != 0)
			{
				for (var t = 0; t < ds_list_size(tree_list); t++)
				{
					if (update_matrix)
						tree_list[|t].update_matrix = true
					else
					{
						var flags = childflags;

						if (!tree_list[|t].inherit_bend && (flags & e_tl_update.BEND) != 0)
							flags -= e_tl_update.BEND
						
						tree_list[|t].update_value_flags = tree_list[|t].update_value_flags | flags
					}
				}
			}
			
			// Update render resource
			if (lasttex != value_inherit[e_value.TEXTURE_OBJ] && tl_get_render_visible())
				tl_update_render_res()
			
			// Update shape matrices, vertex buffers and visibility
			if (type = e_tl_type.MODEL_PART && model_part != null &&
				(transformupdate || model_part_shape_render_matrix_part != model_part))
				tl_update_model_shape_render(appearanceupdate)
			
			update_matrix = false
			update_value_flags = 0
		}

		ds_list_delete(app.project_matrix_update_stack, ds_list_size(app.project_matrix_update_stack) - 1)
	}
	
	if (matrixchanged)
		app.project_matrix_update_id++

	// Update view buffers for accurate object placing
	if (worldupdate)
		render_world_changed()
	else if (viewupdate)
		view_changed()
	
	update_matrix = false
	
	// Inverse kinematics
	if (updateik)
	{
		if (app.project_ik_part_array = null)
		{
			app.project_ik_part_array = []
			with (obj_timeline)
				if (tl_supports_ik())
					array_push(app.project_ik_part_array, id)
		}
		
		tl_update_ik(app.project_ik_part_array)

		var has_copy_bend_target = false;
		with (obj_timeline)
			if (value[e_value.COPY_BEND_TARGET] != null)
				has_copy_bend_target = true
		if (has_copy_bend_target)
			with (app)
				tl_update_matrix(false, false, updatepose)
	}
	
	// Update models with "inherit pose"
	if (updateik && !updatepose && array_length(app.project_inherit_pose_array) > 0)
	{
		for (var i = 0; i < array_length(app.project_inherit_pose_array); i++)
			app.project_inherit_pose_array[i].update_matrix = true
		
		with (app)
			tl_update_matrix(false, false, true)
		
		app.project_inherit_pose_array = []
	}
}
