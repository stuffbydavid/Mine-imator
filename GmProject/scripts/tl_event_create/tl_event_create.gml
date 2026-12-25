/// @desc Create event of a timeline.
/// CppGen int update_value_flags
/// CppGen vec bend_pose_inherit
/// CppGen matrix transform_part_cache_matrix
/// CppGen vec transform_local_pos
/// CppGen vec transform_local_rot
/// CppGen vec transform_local_scale
/// CppGen vec transform_pose_scale
/// CppGen vec transform_part_cache_pos
/// CppGen vec transform_part_cache_rot
/// CppGen matrix matrix_render
/// CppGen matrix matrix_parent
/// CppGen matrix matrix_parent_rotation
/// CppGen matrix matrix_rotation
/// CppGen matrix matrix_parent_position
/// CppGen matrix matrix_parent_pre_ik
/// CppGen matrix matrix_local
/// CppGen array model_part_shape_render_matrix
/// CppGen array model_part_shape_vbuffer
/// CppGen array model_part_shape_hidden

function tl_event_create()
{
	save_id = ""
	save_id = save_id_create()
	loaded = false
	
	type = null
	type_name = ""
	name = ""
	display_name = ""
	temp = null
	has_temp = false
	has_block_tex = false
	has_model_tex = false
	animated = true
	
	color_tag = null
	color_tag_inherit = null
	lock = false
	hide = false
	ghost = false
	delete_ready = false
	
	model_part = null
	model_part_name = ""
	
	model = null
	model_file = null
	model_name = ""
	model_state = []
	
	model_tex = null
	model_tex_material = null
	model_tex_normal = null
	model_texture_name_map = null
	model_texture_material_name_map = null
	model_texture_normal_name_map = null
	
	model_hide_list = null
	model_shape_hide_list = null
	model_color_name_map = null
	model_color_map = null
	
	model_shape_vbuffer_map = null
	model_shape_alpha_map = null
	model_shape_texture_name_map = null
	model_shape_texture_material_name_map = null
	model_shape_texture_normal_name_map = null
	
	model_part_shape_render_matrix = []
	model_part_shape_render_matrix_part = null
	model_part_shape_cache_part = null
	model_part_shape_data_update = true
	model_part_shape_vbuffer = []
	model_part_shape_hidden = []
	
	model_use_blend_color = false
	model_blend_color = c_white
	model_blend_color_default = c_white
	
	part_of = null
	part_list = null
	part_root = null
	
	block_timeline = false
	block_transform = true
	block_build_name = ""
	block_build_state = []
	block_tex = project_pack_res
	block_tex_material = project_pack_res
	block_tex_normal = project_pack_res
	
	block_meshes = []
	block_meshes_edit = []
	block_meshes_num = vec3(1)
	block_meshes_offset = vec3(0)
	block_meshes_min_pos = vec3(0)
	block_meshes_max_pos = vec3(0)
	block_meshes_active = []
	block_meshes_transparent = false
	
	blocks_added_palette = []
	blocks_added = []
	
	scenery_animate = false
	scenery_animate_create = true
	scenery_part_history = null
	scenery_ground_hobj = null
	
	camera_effect_type = e_cam_fx.FADE
	camera_effect_value = null
	camera_effect_enabled = null
	camera_effect_scope = null
	camera_effect_aperture = null
	
	for (var v = 0; v < e_value.amount; v++)
	{
		value_default[v] = app.value_default[v]
		value_inherit[v] = value_default[v]
		value[v] = value_default[v]
	}
	
	for (var t = 0; t < e_value_type.amount; t++)
	{
		value_type[t] = false
		value_type_show[t] = true
	}
	
	show_tool_position = true
	show_tool_rotation = false
	show_tool_bend = false
	show_tool_selected = false
	
	selected = false
	
	keyframe_list = ds_list_create()
	keyframe_prev = null
	keyframe_current = null
	keyframe_next = null
	keyframe_select = null
	keyframe_select_amount = 0
	keyframe_progress = 0
	keyframe_animate = false
	keyframe_loop_start = null
	keyframe_loop_end = null
	keyframe_auto = false
	keyframe_auto_prev = null
	keyframe_auto_next = null
	keyframe_value_cache_valid = false
	keyframe_value_cache_reuse = false
	keyframe_value_cache_current = null
	keyframe_value_cache_next = null
	keyframe_value_cache_animate = false
	keyframe_value_cache_start = null
	keyframe_value_cache_channels = []
	
	world_pos = point3D(0)
	world_pos_rotate = point3D(0)
	world_pos_2d = point2D(0, 0)
	world_pos_2d_error = false
	
	colors_ext = false
	part_mixing_shapes = false
	
	level = 0
	level_display = []
	parent = null
	parent_filter = null
	parent_is_selected = false
	child_is_animated = false
	lock_bend = true
	tree_array = 0
	tree_list = ds_list_create()
	tree_list_filter = ds_list_create()
	tree_extend = false
	tree_contents = array_create(e_tl_type.amount)
	list_mouseon = false
	
	inherit_position = true
	inherit_rotation = true
	inherit_rot_point = false
	inherit_scale = true
	inherit_alpha = false
	inherit_color = false
	inherit_visibility = true
	inherit_bend = false
	inherit_texture = false
	inherit_surface = true
	inherit_subsurface = true
	inherit_glow_color = true
	inherit_select = false
	inherit_pose = false
	
	rot_point_custom = false
	rot_point = point3D(0)
	rot_point_render = point3D(0)
	
	glint_enabled = false
	glint_tex = project_pack_res
	glint_mode = e_glint.ITEM
	glint_scale = 1
	glint_speed = 1
	glint_strength = 1

	glow = false
	glow_texture = true
	only_render_glow = false
	blend_mode = "normal"
	alpha_mode = e_alpha_mode.DEFAULT
	scale_resize = true
	
	render_depth = 0
	render_depth_custom = false
	render_depth_current = 0
	render_depth_custom_current = false
	render_sort_distance = 0
	
	render_depth_list = null
	render_list_update = true
	render_list_camera_from = null
	render_world_bounds = null
	render_world_bounds_id = -1
	render_world_visible = []
	render_world_visible_count = 0
	render_blocks_transparent = false
	
	texture_blur = false
	texture_filtering = false
	shadows = true
	realistic_falloff = false
	ssao = true
	wind = false
	wind_terrain = true
	fog = true
	backfaces = false
	mode_visible = [ true, true, true ]
	
	particle_list = null
	
	cam_surf_required = false
	cam_surf = null
	cam_surf_tmp = null
	cam_goalzoom = null
	
	matrix = MAT_IDENTITY
	matrix_render = MAT_IDENTITY
	matrix_rotation = MAT_IDENTITY
	matrix_local = MAT_IDENTITY
	matrix_parent = MAT_IDENTITY
	matrix_parent_rotation = MAT_IDENTITY
	matrix_parent_position = MAT_IDENTITY
	matrix_parent_pre_ik = MAT_IDENTITY
	
	transform_local_cache_valid = false
	transform_local_pos = vec3(0)
	transform_local_rot = vec3(0)
	transform_local_scale = vec3(1)
	transform_pose_scale = vec3(1)
	transform_part_cache_valid = false
	transform_part_cache_id = null
	transform_part_cache_pos = vec3(0)
	transform_part_cache_rot = vec3(0)
	transform_part_cache_matrix = MAT_IDENTITY
	
	update_matrix = true
	update_value_flags = 0
	
	bend_pose_inherit = vec3(0)
	bend_rot_last = vec3(0)
	bend_model_part_last = null
	bend_style_last = ""
	
	// Only used if the timeline is a banner special block in scenery
	pattern_type = ""
	pattern_base_color = null
	pattern_pattern_list = []
	pattern_color_list = []
	pattern_skin = null
	
	text_vbuffer = [ null, null ]
	text_texture = [ null, null ]
	text_string = ""
	text_res = null
	text_font = project_pack_res
	text_3d = false
	text_3d_prev = false
	text_face_camera = false
	text_aa = false
	text_halign_prev = "center"
	text_valign_prev = "center"
	text_aa_prev = true
	text_outline_size_prev = 3
	
	item_vbuffer = null
	item_slot = 0
	item_sheet = e_item_sheet.SIZE16
	item_res = null
	item_material_res = null
	item_normal_res = null
	item_3d = true
	item_custom_slot = false
	
	render_visible = true
	render_res_diffuse = null
	render_res_material = null
	render_res_normal = null
	
	tex_obj = null
	tex_obj_prev = -5
	tex_obj_material = null
	tex_obj_material_prev = -5
	tex_obj_normal = null
	tex_obj_normal_prev = -5

	placed = false
	place_target = false
	parent_is_placed = false
	parent_is_place_target = false
	
	// Path
	path_update = false
	path_follow_update = false
	path_points_list = ds_list_create()
	path_smooth = true
	path_closed = true
	path_detail = 6
	
	path_table = []
	path_table_matrix = []
	path_length = 1
	
	path_shape = "none"
	path_shape_radius = 8
	path_shape_invert = false
	path_shape_smooth_segments = true
	path_shape_smooth_ring = false
	path_shape_detail = 6
	path_shape_tex_mapped = false
	path_shape_tex_length = 16
	
	path_vbuffer = null
	path_select_vbuffer = null
	
	// Inverse kinematics
	ik_target_prev = null
	ik_target_pos = [ 0, 0, 0 ]
	ik_target_angle_prev = null
	ik_target_angle_pos = [ 0, 0, 0 ]
	ik_matrix_prev = MAT_IDENTITY
	ik_angle_offset_prev = 0
	ik_blend_prev = 0
	
	part_matrix_update_ik = false
	part_joints_pos = []
	part_joints_matrix = []
	part_joints_bone_matrix = []
	part_joint_bend_angle = 0
	
	tl_update_path()
}
