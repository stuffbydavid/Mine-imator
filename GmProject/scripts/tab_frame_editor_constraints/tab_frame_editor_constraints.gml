function tab_frame_editor_constraints()
{
	// Follow path
	tab_frame_editor_path()
	
	// Inverse kinematics
	tab_frame_editor_ik()

	// Copy constraints
	tab_frame_editor_copy_constraints()
	tab_frame_editor_copy_bend()
}

function tab_frame_editor_copy_constraints()
{
	if (!tl_edit.value_type[e_value_type.TRANSFORM_POS] || tl_edit.type = e_tl_type.PATH || tl_edit.type = e_tl_type.PATH_POINT)
		return 0

	var axisnames = [ "x", "y", "z" ];
	var offset_mul = max(1, point3D_distance(tl_edit.world_pos, cam_from)) / 100;
	var snapval = (dragger_snap ? setting_snap_size_position : snap_min);
	var target_text;

	// Copy position
	tab_control_switch()
	draw_button_collapse("frame_editor/copy_position", collapse_map[?"frame_editor/copy_position"], null, true, "frame_editor/copy_position")
	tab_next()
	if (collapse_map[?"frame_editor/copy_position"])
	{
		tab_collapse_start()
		target_text = (tl_edit.value[e_value.POS_TARGET] != null ? tl_edit.value[e_value.POS_TARGET].display_name : text_get("list/none"))
		tab_control_menu()
		draw_button_menu("frame_editor/copy_position/target", e_menu.TIMELINE, dx, dy, dw, 24, tl_edit.value[e_value.POS_TARGET], target_text, action_tl_frame_copy_pos_target)
		tab_next()

		tab_control_meter()
		draw_meter("frame_editor/copy_position/blend", dx, dy, dw, round(tl_edit.value[e_value.COPY_POS_BLEND] * 100), 0, 100, 100, 1, tab.constraints.tbx_copy_pos_blend, action_tl_frame_copy_pos_blend)
		tab_next()

		for (var axis = X; axis <= Z; axis++)
			togglebutton_add("frame_editor/copy_position/" + axisnames[axis], null, !tl_edit.value[e_value.COPY_POS_X + axis], tl_edit.value[e_value.COPY_POS_X + axis], action_tl_frame_copy_pos_axis, axis)
		tab_control_togglebutton()
		draw_togglebutton("frame_editor/copy_position/axis", dx, dy)
		tab_next()

		for (var axis = X; axis <= Z; axis++)
			textfield_group_add("frame_editor/copy_position/" + axisnames[axis], tl_edit.value[e_value.COPY_POS_OFFSET_X + axis], 0, action_tl_frame_copy_pos_offset, axis, tab.constraints.tbx_copy_pos_offset[axis], null, offset_mul)
		tab_control_textfield_group(false)
		draw_textfield_group("frame_editor/copy_position/offset", dx, dy, dw, null, -no_limit, no_limit, snapval, false, true, 1)
		tab_next()

		tab_control_switch()
		draw_switch("frame_editor/copy_position/child", dx, dy, tl_edit.value[e_value.COPY_POS_CHILD], action_tl_frame_copy_pos_child)
		tab_next()

		tab_control_switch()
		draw_switch("frame_editor/copy_position/bend", dx, dy, tl_edit.value[e_value.COPY_POS_BEND], action_tl_frame_copy_pos_bend)
		tab_next()
		tab_collapse_end()
	}

	// Copy rotation
	tab_control_switch()
	draw_button_collapse("frame_editor/copy_rotation", collapse_map[?"frame_editor/copy_rotation"], null, true, "frame_editor/copy_rotation")
	tab_next()
	if (collapse_map[?"frame_editor/copy_rotation"])
	{
		tab_collapse_start()
		target_text = (tl_edit.value[e_value.ROT_TARGET] != null ? tl_edit.value[e_value.ROT_TARGET].display_name : text_get("list/none"))
		tab_control_menu()
		draw_button_menu("frame_editor/copy_rotation/target", e_menu.TIMELINE, dx, dy, dw, 24, tl_edit.value[e_value.ROT_TARGET], target_text, action_tl_frame_copy_rot_target)
		tab_next()

		tab_control_meter()
		draw_meter("frame_editor/copy_rotation/blend", dx, dy, dw, round(tl_edit.value[e_value.COPY_ROT_BLEND] * 100), 0, 100, 100, 1, tab.constraints.tbx_copy_rot_blend, action_tl_frame_copy_rot_blend)
		tab_next()

		for (var axis = X; axis <= Z; axis++)
			togglebutton_add("frame_editor/copy_rotation/" + axisnames[axis], null, !tl_edit.value[e_value.COPY_ROT_X + axis], tl_edit.value[e_value.COPY_ROT_X + axis], action_tl_frame_copy_rot_axis, axis)
		tab_control_togglebutton()
		draw_togglebutton("frame_editor/copy_rotation/axis", dx, dy)
		tab_next()

		for (var axis = X; axis <= Z; axis++)
			textfield_group_add("frame_editor/copy_rotation/" + axisnames[axis], tl_edit.value[e_value.COPY_ROT_OFFSET_X + axis], 0, action_tl_frame_copy_rot_offset, axis, tab.constraints.tbx_copy_rot_offset[axis])
		tab_control_textfield_group(false)
		draw_textfield_group("frame_editor/copy_rotation/offset", dx, dy, dw, 0.1, -no_limit, no_limit, snapval, false, true, 1)
		tab_next()

		tab_control_switch()
		draw_switch("frame_editor/copy_rotation/bend", dx, dy, tl_edit.value[e_value.COPY_ROT_BEND], action_tl_frame_copy_rot_bend)
		tab_next()
		tab_collapse_end()
	}

	// Copy scale
	tab_control_switch()
	draw_button_collapse("frame_editor/copy_scale", collapse_map[?"frame_editor/copy_scale"], null, true, "frame_editor/copy_scale")
	tab_next()
	if (collapse_map[?"frame_editor/copy_scale"])
	{
		tab_collapse_start()
		target_text = (tl_edit.value[e_value.SCALE_TARGET] != null ? tl_edit.value[e_value.SCALE_TARGET].display_name : text_get("list/none"))
		tab_control_menu()
		draw_button_menu("frame_editor/copy_scale/target", e_menu.TIMELINE, dx, dy, dw, 24, tl_edit.value[e_value.SCALE_TARGET], target_text, action_tl_frame_copy_scale_target)
		tab_next()

		tab_control_meter()
		draw_meter("frame_editor/copy_scale/blend", dx, dy, dw, round(tl_edit.value[e_value.COPY_SCALE_BLEND] * 100), 0, 100, 100, 1, tab.constraints.tbx_copy_scale_blend, action_tl_frame_copy_scale_blend)
		tab_next()

		for (var axis = X; axis <= Z; axis++)
			togglebutton_add("frame_editor/copy_scale/" + axisnames[axis], null, !tl_edit.value[e_value.COPY_SCALE_X + axis], tl_edit.value[e_value.COPY_SCALE_X + axis], action_tl_frame_copy_scale_axis, axis)
		tab_control_togglebutton()
		draw_togglebutton("frame_editor/copy_scale/axis", dx, dy)
		tab_next()
		tab_collapse_end()
	}
}

function tab_frame_editor_copy_bend()
{
	if (tl_edit.type != e_tl_type.MODEL_PART || !tl_edit.value_type[e_value_type.TRANSFORM_BEND] || tl_edit.model_part = null || tl_edit.model_part.bend_part = null)
		return 0

	var axisnames = [ "x", "y", "z" ];
	var target_text;
	tab_control_switch()
	draw_button_collapse("frame_editor/copy_bend", collapse_map[?"frame_editor/copy_bend"], null, true, "frame_editor/copy_bend")
	tab_next()
	if (collapse_map[?"frame_editor/copy_bend"])
	{
		tab_collapse_start()
		target_text = (tl_edit.value[e_value.COPY_BEND_TARGET] != null ? tl_edit.value[e_value.COPY_BEND_TARGET].display_name : text_get("list/none"))
		tab_control_menu()
		draw_button_menu("frame_editor/copy_bend/target", e_menu.TIMELINE, dx, dy, dw, 24, tl_edit.value[e_value.COPY_BEND_TARGET], target_text, action_tl_frame_copy_bend_target)
		tab_next()

		tab_control_meter()
		draw_meter("frame_editor/copy_bend/blend", dx, dy, dw, round(tl_edit.value[e_value.COPY_BEND_BLEND] * 100), 0, 100, 100, 1, tab.constraints.tbx_copy_bend_blend, action_tl_frame_copy_bend_blend)
		tab_next()

		for (var axis = X; axis <= Z; axis++)
			togglebutton_add("frame_editor/copy_bend/" + axisnames[axis], null, !tl_edit.value[e_value.COPY_BEND_X + axis], tl_edit.value[e_value.COPY_BEND_X + axis], action_tl_frame_copy_bend_axis, axis)
		tab_control_togglebutton()
		draw_togglebutton("frame_editor/copy_bend/axis", dx, dy)
		tab_next()
		tab_collapse_end()
	}
}

function tl_copy_constraint_depends_on(timeline, source, depth = 0)
{
	if (timeline = null || !instance_exists(timeline))
		return false

	if (timeline = source)
		return true

	if (depth > ds_list_size(app.project_timeline_list))
		return true

	if (timeline.object_index != obj_timeline)
		return false

	if (timeline.parent != app && tl_copy_constraint_depends_on(timeline.parent, source, depth + 1))
		return true

	var target_values = [ e_value.PATH_OBJ, e_value.IK_TARGET, e_value.IK_TARGET_ANGLE, e_value.POS_TARGET, e_value.ROT_TARGET, e_value.SCALE_TARGET, e_value.COPY_BEND_TARGET ];
	for (var i = 0; i < array_length(target_values); i++)
	{
		var target = timeline.value[target_values[i]];
		if (target != null && tl_copy_constraint_depends_on(target, source, depth + 1))
			return true
	}

	return false
}

function tl_copy_constraint_target_valid(source, target, bend = false)
{
	if (target = null || !instance_exists(target) || target.object_index != obj_timeline || target = source)
		return false

	if (bend && (target.type != e_tl_type.MODEL_PART || target.model_part = null || target.model_part.bend_part = null))
		return false

	return !tl_copy_constraint_depends_on(target, source)
}

function action_tl_frame_copy_pos_target(target)
{
	if (target != null && !tl_copy_constraint_target_valid(tl_edit, target))
		target = null

	tl_value_set_start(action_tl_frame_copy_pos_target, false)
	tl_value_set(e_value.POS_TARGET, target, false)

	if (target != null && is_array(target.matrix))
	{
		var targetmat = matrix_copy(target.matrix);
		if (tl_edit.value[e_value.COPY_POS_BEND] && target.type = e_tl_type.MODEL_PART && target.model_part != null && target.model_part.bend_part != null)
		{
			var targetbend = vec3(target.value_inherit[e_value.BEND_ANGLE_X], target.value_inherit[e_value.BEND_ANGLE_Y], target.value_inherit[e_value.BEND_ANGLE_Z]);
			targetmat = matrix_multiply(model_part_get_bend_matrix(target.model_part, targetbend, point3D(0)), targetmat)
		}

		var worldpos = matrix_position(tl_edit.matrix);
		var localpos = point3D(0);
		var targetpos = matrix_position(targetmat);
		if (tl_edit.value[e_value.COPY_POS_CHILD])
			localpos = matrix_position(matrix_multiply(matrix_create(worldpos, vec3(0), vec3(1)), matrix_inverse_ext(targetmat)))

		for (var axis = X; axis <= Z; axis++)
		{
			var offset = (tl_edit.value[e_value.COPY_POS_CHILD] ? localpos[axis] - tl_edit.value[e_value.POS_X + axis] : worldpos[axis] - targetpos[axis] - tl_edit.value[e_value.POS_X + axis]);
			tl_value_set(e_value.COPY_POS_OFFSET_X + axis, offset, false)
		}
	}

	tl_value_set_done()
}

function action_tl_frame_copy_rot_target(target)
{
	if (target != null && !tl_copy_constraint_target_valid(tl_edit, target))
		target = null
	tl_value_set_start(action_tl_frame_copy_rot_target, false)
	tl_value_set(e_value.ROT_TARGET, target, false)
	tl_value_set_done()
}

function action_tl_frame_copy_scale_target(target)
{
	if (target != null && !tl_copy_constraint_target_valid(tl_edit, target))
		target = null
	tl_value_set_start(action_tl_frame_copy_scale_target, false)
	tl_value_set(e_value.SCALE_TARGET, target, false)
	tl_value_set_done()
}

function action_tl_frame_copy_bend_target(target)
{
	if (target != null && !tl_copy_constraint_target_valid(tl_edit, target, true))
		target = null
	tl_value_set_start(action_tl_frame_copy_bend_target, false)
	tl_value_set(e_value.COPY_BEND_TARGET, target, false)
	tl_value_set_done()
}

function action_tl_frame_copy_pos_blend(value, add)
{
	tl_value_set_start(action_tl_frame_copy_pos_blend, true)
	tl_value_set(e_value.COPY_POS_BLEND, value / 100, add)
	tl_value_set_done()
}

function action_tl_frame_copy_rot_blend(value, add)
{
	tl_value_set_start(action_tl_frame_copy_rot_blend, true)
	tl_value_set(e_value.COPY_ROT_BLEND, value / 100, add)
	tl_value_set_done()
}

function action_tl_frame_copy_scale_blend(value, add)
{
	tl_value_set_start(action_tl_frame_copy_scale_blend, true)
	tl_value_set(e_value.COPY_SCALE_BLEND, value / 100, add)
	tl_value_set_done()
}

function action_tl_frame_copy_bend_blend(value, add)
{
	tl_value_set_start(action_tl_frame_copy_bend_blend, true)
	tl_value_set(e_value.COPY_BEND_BLEND, value / 100, add)
	tl_value_set_done()
}

function action_tl_frame_copy_pos_axis(enabled)
{
	tl_value_set_start(action_tl_frame_copy_pos_axis, true)
	tl_value_set(e_value.COPY_POS_X + axis_edit, enabled, false)
	tl_value_set_done()
}

function action_tl_frame_copy_rot_axis(enabled)
{
	tl_value_set_start(action_tl_frame_copy_rot_axis, true)
	tl_value_set(e_value.COPY_ROT_X + axis_edit, enabled, false)
	tl_value_set_done()
}

function action_tl_frame_copy_scale_axis(enabled)
{
	tl_value_set_start(action_tl_frame_copy_scale_axis, true)
	tl_value_set(e_value.COPY_SCALE_X + axis_edit, enabled, false)
	tl_value_set_done()
}

function action_tl_frame_copy_bend_axis(enabled)
{
	tl_value_set_start(action_tl_frame_copy_bend_axis, true)
	tl_value_set(e_value.COPY_BEND_X + axis_edit, enabled, false)
	tl_value_set_done()
}

function action_tl_frame_copy_pos_offset(value, add)
{
	tl_value_set_start(action_tl_frame_copy_pos_offset, true)
	tl_value_set(e_value.COPY_POS_OFFSET_X + axis_edit, value, add)
	tl_value_set_done()
}

function action_tl_frame_copy_rot_offset(value, add)
{
	tl_value_set_start(action_tl_frame_copy_rot_offset, true)
	tl_value_set(e_value.COPY_ROT_OFFSET_X + axis_edit, value, add)
	tl_value_set_done()
}

function action_tl_frame_copy_pos_child(enabled)
{
	tl_value_set_start(action_tl_frame_copy_pos_child, true)
	tl_value_set(e_value.COPY_POS_CHILD, enabled, false)
	tl_value_set_done()
}

function action_tl_frame_copy_pos_bend(enabled)
{
	tl_value_set_start(action_tl_frame_copy_pos_bend, true)
	tl_value_set(e_value.COPY_POS_BEND, enabled, false)
	tl_value_set_done()
}

function action_tl_frame_copy_rot_bend(enabled)
{
	tl_value_set_start(action_tl_frame_copy_rot_bend, true)
	tl_value_set(e_value.COPY_ROT_BEND, enabled, false)
	tl_value_set_done()
}
