function app_startup_interface_build()
{
	build_type = e_tl_type.BLOCK
	
	build_structure = null
	build_structure_custom = false
	build_second_show = false
	
	build_first_person = false
	build_first_person_fast = false
	build_first_person_second = false
	build_first_person_exit = false
	build_first_person_lock = false
	build_first_person_move_speed_scroll = 1
	build_first_person_mouse_x = 0
	build_first_person_mouse_y = 0
	build_first_person_mouse_previous_x = 0
	build_first_person_mouse_previous_y = 0
	
	build_timeline = false
	build_timeline_required = false
	build_timeline_default = false

	// Build settings
	build_settings = new_obj(obj_build_settings)
	with (build_settings)
	{
		temp_event_create()
		
		temp = id
		type = e_temp_type.BLOCK
		block_state = array_copy_1d(mc_assets.block_name_map[?block_name].default_state)
		sign_front_text = true
		sign_back_text = false
		
		temp_update_rot_point()
		preview = null
	}

	build_hotbar_current = null
	build_hotbar_slot = 0
	build_hotbar_hide = false

	build_drag_block = null
	build_drag_res = null
	build_drag_active = false
	build_drag_copy = false
	build_drag_source = null
	build_drag_source_slot = -1
	build_drag_target = null
	build_drag_target_slot = -1
	build_drag_insert = false

	build_box = null
	build_box_top = null
	build_box_render = null
	build_box_matrix = MAT_IDENTITY
	
	// Create box wireframe meshes (full and top only for ground placement)
	var boxsize, boxmesh, topmesh;
	boxsize = block_half_size * 1.0025
	boxmesh = [
		[
			point3D(-boxsize, -boxsize, -boxsize),
			point3D( boxsize, -boxsize, -boxsize),
			point3D( boxsize,  boxsize, -boxsize),
			point3D(-boxsize,  boxsize, -boxsize),
			point3D(-boxsize, -boxsize,  boxsize),
			point3D( boxsize, -boxsize,  boxsize),
			point3D( boxsize,  boxsize,  boxsize),
			point3D(-boxsize,  boxsize,  boxsize)
		],
		[ 0, 1, 1, 2, 2, 3, 3, 0, 0, 4, 1, 5, 2, 6, 3, 7, 4, 5, 5, 6, 6, 7, 7, 4 ]
	]
	topmesh = [
		[
			point3D(-boxsize, -boxsize, boxsize),
			point3D( boxsize, -boxsize, boxsize),
			point3D( boxsize,  boxsize, boxsize),
			point3D(-boxsize,  boxsize, boxsize)
		],
		[ 0, 1, 1, 2, 2, 3, 3, 0 ]
	]
	
	for (var m = 0; m < 2; m++)
	{
		var mesh, points, edges;
		mesh = m = 0 ? boxmesh : topmesh
		points = mesh[0]
		edges = mesh[1]
		
		vbuffer_current = vertex_create_buffer()
		vertex_begin(vbuffer_current, vertex_format)
		
		for (var i = 0; i < array_length(edges); i += 2)
		{
			var a, b, dir;
			a = points[edges[i]]
			b = points[edges[i + 1]]
			dir = vec3_normalize(vec3_sub(b, a))
			
			vertex_add(a, dir, vec2(0, 0))
			vertex_add(b, dir, vec2(1, 0))
			vertex_add(a, dir, vec2(0, 1))
			vertex_add(b, dir, vec2(1, 0))
			vertex_add(b, dir, vec2(1, 1))
			vertex_add(a, dir, vec2(0, 1))
		}
		
		vertex_end(vbuffer_current)
		vertex_freeze(vbuffer_current)
		
		if (m = 0)
			build_box = vbuffer_current
		else
			build_box_top = vbuffer_current
	}
}
