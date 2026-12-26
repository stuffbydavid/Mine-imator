/// @arg radius
/// @arg texcoord1
/// @arg texcoord2
/// @arg texhorflip
/// @arg texverflip
/// @arg detail
/// @arg smooth
/// @arg closed
/// @arg invert
/// @arg mapped

function vbuffer_create_cone(rad, tex1, tex2, thflip, tvflip, detail, smooth, closed, invert, mapped)
{
	vbuffer_start()
	
	tex1[X] += 0.25
	tex2[X] += 0.25
	
	for (var segment = 0; segment < detail; segment++)
	{
		var ip, i, angle1, angle2;
		var n1x, n1y, n2x, n2y;
		var x1, y1, x2, y2;
		var texsize, texmid;
		ip = segment / detail
		i = (segment + 1) / detail
		angle1 = ip * pi * 2
		angle2 = ((segment + 1) mod detail) / detail * pi * 2
		texsize = point2D_sub(tex2, tex1)
		texmid = point2D_add(tex1, vec2_mul(texsize, 1 / 2))
		
		n1x = cos(angle1)
		n1y = -sin(angle1)
		n2x = cos(angle2)
		n2y = -sin(angle2)
		x1 = n1x * rad
		y1 = n1y * rad
		x2 = n2x * rad
		y2 = n2y * rad
		
		if (mapped)
		{
			texsize = vec2(0.5 * thflip, tvflip)
			texmid[Y] = texsize[Y] / 2
		}
		
		if (closed)
		{
			if (mapped)
				texmid[X] = 3 / 4
			
			// Bottom
			vbuffer_add_triangle_real(0, 0, -rad, x1, y1, -rad, x2, y2, -rad,
								texmid[X], texmid[Y], 
								texmid[X] + cos(angle1) * (texsize[X] / 2), texmid[Y] + sin(angle1) * (texsize[Y] / 2),
								texmid[X] + cos(angle2) * (texsize[X] / 2), texmid[Y] + sin(angle2) * (texsize[Y] / 2), invert)
		}
		
		// Sides
		if (mapped)
		{
			texmid[X] = 1 / 4
			tex1 = point2D(0, 0)
			tex2 = point2D(abs(texsize[X]), abs(texsize[Y]))
			
			if (thflip < 0)
			{
				var tmp = tex1[X];
				tex1[X] = tex2[X]
				tex2[X] = tmp
			}
			
			if (tvflip < 0)
			{
				var tmp = tex1[Y];
				tex1[Y] = tex2[Y]
				tex2[Y] = tmp
			}
		}
		
		var u1, u2, vbase;
		var pos1, pos2, postip;
		var uv1, uv2, uvtip;
		u1 = tex1[X] + texsize[X] * ip
		u2 = tex1[X] + texsize[X] * i
		vbase = tex1[Y] + texsize[Y]
		pos1 = point3D(x1, y1, -rad)
		pos2 = point3D(x2, y2, -rad)
		postip = point3D(0, 0, rad)
		uv1 = point2D(u1, vbase)
		uv2 = point2D(u2, vbase)
		uvtip = point2D(u2, tex1[Y])

		if (!smooth)
		{
			vbuffer_add_triangle(postip, pos2, pos1, uvtip, uv2, uv1, null, null, null, invert)
			continue
		}

		// The side rises two radii for one radius of taper
		var dir, normal1, normal2, normaltip;
		dir = invert ? -1 : 1
		normal1 = vec3_normalize(vec3(n1x * dir, n1y * dir, dir / 2))
		normal2 = vec3_normalize(vec3(n2x * dir, n2y * dir, dir / 2))
		normaltip = vec3(0, 0, dir)

		if (invert)
		{
			var tmp = pos1;
			pos1 = pos2
			pos2 = tmp
			tmp = uv1
			uv1 = uv2
			uv2 = tmp
			tmp = normal1
			normal1 = normal2
			normal2 = tmp
		}

		// Halve each ring down to 1/256 of the base radius before closing the tip
		repeat (8)
		{
			var ringz, ring1, ring2, ringv, ringuv1, ringuv2;
			ringz = (pos1[Z] + rad) / 2
			ring1 = point3D(pos1[X] / 2, pos1[Y] / 2, ringz)
			ring2 = point3D(pos2[X] / 2, pos2[Y] / 2, ringz)
			ringv = (uv1[Y] + uvtip[Y]) / 2
			ringuv1 = point2D((uv1[X] + uvtip[X]) / 2, ringv)
			ringuv2 = point2D((uv2[X] + uvtip[X]) / 2, ringv)

			vbuffer_add_triangle(ring1, ring2, pos1, ringuv1, ringuv2, uv1, normal1, normal2, normal1)
			vbuffer_add_triangle(pos1, ring2, pos2, uv1, ringuv2, uv2, normal1, normal2, normal2)

			pos1 = ring1
			pos2 = ring2
			uv1 = ringuv1
			uv2 = ringuv2
		}

		vbuffer_add_triangle(postip, pos2, pos1, uvtip, uv2, uv1, normaltip, normal2, normal1)
	}
	
	return vbuffer_done()
}
