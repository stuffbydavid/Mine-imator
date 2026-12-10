/// @desc Updates sun cascades based on camera info.
/// @arg direction

function render_high_shadows_update_cascades(dir)
{
	// Define cascade bounds
	var cascades, maxdis;
	switch (render_cascades_count)
	{
		case 1: cascades = [ 0, 1 ]; maxdis = 2500; break
		case 2: cascades = [ 0, 0.15, 1 ]; maxdis = 4000; break
		case 3: cascades = [ 0, 0.035, 0.25, 1 ]; maxdis = 7500; break
	}
	
	var pool, startz, endz, disz;
	pool = render_surface_pool_current
	startz = cam_near
	endz = max(startz + 0.001, min(cam_far_prev, maxdis))
	disz = endz - startz
	render_shadow_distance = endz

	// Cached depth maps must retain the matrices used to render them
	var fitsettings, fitchanged;
	fitsettings = [ cam_near, cam_far_prev, cam_fov, render_ratio, render_cascades_count, project_render_shadows_sun_buffer_size,
		cam_from[X], cam_from[Y], cam_from[Z], cam_to[X], cam_to[Y], cam_to[Z], cam_up[X], cam_up[Y], cam_up[Z], dir[X], dir[Y], dir[Z] ]
	fitchanged = !array_equals(pool.sun_fit_settings, fitsettings)

	if (fitchanged)
	{
		for (var i = 0; i < 3; i++)
			ds_map_delete(render_shadow_cache_ready, "sun" + string(i))

		pool.sun_fit_settings = fitsettings
	}
	
	// Get the camera projection and light basis
	var mv, mp, sunmatv, sunup, matbias, matdepth;
	mv = matrix_create_lookat(cam_from, cam_to, cam_up)
	mp = matrix_build_projection_perspective_fov(-cam_fov, -render_ratio, cam_near, cam_far_prev)
	sunup = abs(dir[Z]) < 0.999 ? vec3(0, 0, 1) : vec3(0, 1, 0)
	sunmatv = matrix_create_lookat(dir, vec3(0), sunup)

	// Convert -1->1 to 0->1 for shader sampling and native D3D depth
	matbias = [ 0.5, 0, 0, 0,
				0, 0.5, 0, 0,
				0, 0, 0.5, 0,
				0.5, 0.5, 0.5, 1 ]
	matdepth = [ 1, 0, 0, 0,
				 0, 1, 0, 0,
				 0, 0, 0.5, 0,
				 0, 0, 0.5, 1 ]
	
	for (var i = 0; i < render_cascades_count; i++)
	{
		if (render_shadow_cache_enabled && ds_map_exists(render_shadow_cache_ready, "sun" + string(i)))
			continue
		
		// Calculate frustum splits of the camera
		var cascade, zn, zf, submp;
		cascade = render_cascades[i]
		zn = startz + cascades[i] * disz
		zf = startz + cascades[i + 1] * disz
		submp = matrix_build_projection_perspective_fov(-cam_fov, -render_ratio, zn, zf)
		cascade.build(matrix_multiply(mv, submp))

		// Fit the camera frustum split in light space
		var orthomin, orthomax;
		orthomin = [ no_limit, no_limit, no_limit, no_limit ]
		orthomax = [ -no_limit, -no_limit, -no_limit, -no_limit ]

		for (var j = 0; j < 8; j++)
		{
			var corner = vec4_mul_matrix(cascade.corners[j], sunmatv);
			orthomin = vec4_min(orthomin, corner)
			orthomax = vec4_max(orthomax, corner)
		}

		// Caster depth coverage
		orthomin[Z] = -30000
		orthomax[Z] += 100

		// Size the shadow square from the longest frustum diagonal
		var diagonal, wid, hei, dif;
		diagonal = vec3_length(vec3_sub(cascade.corners[1], cascade.corners[3]))
		diagonal = max(diagonal, vec3_length(vec3_sub(cascade.corners[1], cascade.corners[7])))
		cascade.worldSize = diagonal
		wid = orthomax[X] - orthomin[X]
		hei = orthomax[Y] - orthomin[Y]

		dif = diagonal - hei
		if (dif > 0)
		{
			orthomax[Y] += dif / 2
			orthomin[Y] -= dif / 2
		}

		dif = diagonal - wid
		if (dif > 0)
		{
			orthomax[X] += dif / 2
			orthomin[X] -= dif / 2
		}

		// Align the shadow bounds to whole texels
		var pixelsize = diagonal / project_render_shadows_sun_buffer_size;
		orthomax[X] = round(orthomax[X] / pixelsize) * pixelsize
		orthomin[X] = round(orthomin[X] / pixelsize) * pixelsize
		orthomax[Y] = round(orthomax[Y] / pixelsize) * pixelsize
		orthomin[Y] = round(orthomin[Y] / pixelsize) * pixelsize

		if (false) // Debug cascade bounds
		{
			var lightpoints, lightatvinv;
			lightpoints = [
				point3D(orthomin[X], orthomax[Y], orthomax[Z]),
				point3D(orthomin[X], orthomin[Y], orthomax[Z]),
				point3D(orthomax[X], orthomin[Y], orthomax[Z]),
				point3D(orthomax[X], orthomax[Y], orthomax[Z]),
				point3D(orthomin[X], orthomax[Y], orthomin[Z]),
				point3D(orthomin[X], orthomin[Y], orthomin[Z]),
				point3D(orthomax[X], orthomin[Y], orthomin[Z]),
				point3D(orthomax[X], orthomax[Y], orthomin[Z])
			]
			lightatvinv = matrix_inverse_ext(sunmatv)
			
			for (var j = 0; j < 8; j++)
				cascade.corners[j] = point3D_mul_matrix(lightpoints[j], lightatvinv)
			
			cascade.build_vbuffer(i = 0 ? c_red : (i = 1 ? c_lime : c_blue))
		}
		
		// Set projection for cascade
		cascade.near = orthomin[Z]
		cascade.far = orthomax[Z]
		cascade.matView = sunmatv
		cascade.matProj = matrix_create_ortho(orthomin[X], orthomax[X], orthomax[Y], orthomin[Y], -orthomin[Z], -orthomax[Z])
		
		cascade.matBias = matrix_multiply(matrix_multiply(cascade.matView, cascade.matProj), matbias)
		
		// D3D depth need 0->1 clipping
		if (graphics_api_get() != "GL")
			cascade.matProj = matrix_multiply(cascade.matProj, matdepth)
		
		// Set clip end
		cascade.clipEndDepth = zf * mp[@ 10] + mp[@ 14]
	}
}
