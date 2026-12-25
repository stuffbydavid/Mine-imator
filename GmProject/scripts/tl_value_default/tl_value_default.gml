function tl_value_default(valueid)
{
	if (valueid >= e_value.ENV_GRASS_COLOR && valueid <= e_value.ENV_LEAVES_MANGROVE_COLOR)
		return app.env_color_list[valueid - e_value.ENV_GRASS_COLOR]
	
	switch (valueid)
	{
		case e_value.SCA_X:
		case e_value.SCA_Y:
		case e_value.SCA_Z:
		case e_value.ALPHA:
		case e_value.ROUGHNESS:
		case e_value.NORMAL_STRENGTH: return 1
		case e_value.SUBSURFACE: return 0
		case e_value.SUBSURFACE_RADIUS_RED:
		case e_value.SUBSURFACE_RADIUS_GREEN:
		case e_value.SUBSURFACE_RADIUS_BLUE:
		case e_value.WIND_INFLUENCE: return 1
		case e_value.GLOW_COLOR:
		case e_value.RGB_MUL:
		case e_value.HSB_MUL: 
		case e_value.SUBSURFACE_COLOR: return c_white
		case e_value.TEXT_OUTLINE_COLOR: return c_text_outline
		case e_value.TEXT_OUTLINE_SIZE: return 3
		case e_value.SPAWN: return true
		case e_value.FREEZE:
		case e_value.CLEAR:
		case e_value.CUSTOM_SEED: return false
		case e_value.SEED: return ceil(random(32000))
		case e_value.FORCE: return 1
		case e_value.FORCE_DIRECTIONAL:
		case e_value.FORCE_VORTEX: return 0
		case e_value.LIGHT_COLOR: return c_white
		case e_value.LIGHT_STRENGTH:
		case e_value.LIGHT_SPECULAR_STRENGTH: return 1
		case e_value.LIGHT_SIZE: return 2
		case e_value.LIGHT_RANGE: return 250
		case e_value.LIGHT_FADE_SIZE: return 0.5
		case e_value.LIGHT_SPOT_RADIUS: return 50
		case e_value.LIGHT_SPOT_SHARPNESS: return 0.5
		case e_value.CAM_FOV: return 45
		case e_value.CAM_FX_TONEMAPPER: return default_tonemapper
		case e_value.CAM_FX_EXPOSURE: return 1
		case e_value.CAM_FX_GAMMA: return default_gamma
		case e_value.CAM_FX_BLADE_AMOUNT:
		case e_value.CAM_FX_BLADE_ANGLE:
		case e_value.CAM_FX_BLADE_STRETCH: return 0
		case e_value.CAM_ROTATE_DISTANCE: return 100
		case e_value.CAM_FX_SHAKE_MODE: return 0
		case e_value.CAM_FX_SHAKE_STRENGTH_X:
		case e_value.CAM_FX_SHAKE_STRENGTH_Y:
		case e_value.CAM_FX_SHAKE_STRENGTH_Z:
		case e_value.CAM_FX_SHAKE_SPEED_X:
		case e_value.CAM_FX_SHAKE_SPEED_Y:
		case e_value.CAM_FX_SHAKE_SPEED_Z: return 1
		case e_value.CAM_FX_DOF_RANGE: return 100
		case e_value.CAM_FX_DOF_FADE_SIZE: return 100
		case e_value.CAM_FX_DOF_BLUR_SIZE: return .015
		case e_value.CAM_FX_DOF_BLUR_RATIO:
		case e_value.CAM_FX_DOF_BIAS:
		case e_value.CAM_FX_DOF_THRESHOLD:
		case e_value.CAM_FX_DOF_GAIN: return 0
		case e_value.CAM_FX_DOF_FRINGE_RED:
		case e_value.CAM_FX_DOF_FRINGE_GREEN:
		case e_value.CAM_FX_DOF_FRINGE_BLUE: return 1
		case e_value.CAM_FX_DOF_FRINGE_ANGLE_RED: return 90
		case e_value.CAM_FX_DOF_FRINGE_ANGLE_GREEN: return -135
		case e_value.CAM_FX_DOF_FRINGE_ANGLE_BLUE: return -45
		case e_value.CAM_FX_BLOOM_THRESHOLD: return .85
		case e_value.CAM_FX_BLOOM_TRANSITION: return .5
		case e_value.CAM_FX_BLOOM_INTENSITY: return 1
		case e_value.CAM_FX_BLOOM_RADIUS: return 1
		case e_value.CAM_FX_BLOOM_RATIO: return 0
		case e_value.CAM_FX_BLOOM_BLEND: return c_white
		case e_value.CAM_FX_LENS_DIRT_BLOOM:
		case e_value.CAM_FX_LENS_DIRT_GLOW: return true
		case e_value.CAM_FX_LENS_DIRT_RADIUS: return .5
		case e_value.CAM_FX_LENS_DIRT_INTENSITY: return .8
		case e_value.CAM_FX_LENS_DIRT_POWER: return 1.5
		case e_value.CAM_FX_CONTRAST:
		case e_value.CAM_FX_BRIGHTNESS: return 0
		case e_value.CAM_FX_SATURATION: return 1
		case e_value.CAM_FX_VIBRANCE: return 0
		case e_value.CAM_FX_COLOR_BURN: return c_white
		case e_value.CAM_FX_MOTION_BLUR_STRENGTH: return 1
		case e_value.CAM_FX_GRAIN_STRENGTH:
		case e_value.CAM_FX_GRAIN_SATURATION: return .10
		case e_value.CAM_FX_GRAIN_SIZE:
		case e_value.CAM_FX_VIGNETTE_RADIUS: return 1
		case e_value.CAM_FX_VIGNETTE_SOFTNESS: return 0.5
		case e_value.CAM_FX_VIGNETTE_STRENGTH: return 1
		case e_value.CAM_FX_VIGNETTE_COLOR: return c_black
		case e_value.CAM_FX_CA_BLUR_AMOUNT: return 0.05
		case e_value.CAM_FX_CA_RED_OFFSET: return .12
		case e_value.CAM_FX_CA_GREEN_OFFSET: return .08
		case e_value.CAM_FX_CA_BLUE_OFFSET: return .04
		case e_value.CAM_FX_DISTORT_ZOOM_AMOUNT: return 1
		case e_value.CAM_FX_DISTORT_AMOUNT: return .05
		case e_value.CAM_WIDTH: return 1280
		case e_value.CAM_HEIGHT: return 720
		case e_value.CAM_SIZE_USE_PROJECT:
		case e_value.CAM_SIZE_KEEP_ASPECT_RATIO: return true
		case e_value.ENV_IMAGE_SHOW: return app.env_background_image_show
		case e_value.ENV_IMAGE_ROTATION: return app.env_background_image_rotation
		case e_value.ENV_SKY_SUN_ANGLE: return app.env_sky_sun_angle
		case e_value.ENV_SKY_MOON_ANGLE: return app.env_sky_moon_angle
		case e_value.ENV_SKY_SUN_SCALE: return app.env_sky_sun_scale
		case e_value.ENV_SKY_MOON_SCALE: return app.env_sky_moon_scale
		case e_value.ENV_SKY_MOON_PHASE: return app.env_sky_moon_phase
		case e_value.ENV_SKY_TIME: return app.env_sky_time
		case e_value.ENV_SKY_ROTATION: return app.env_sky_rotation
		case e_value.ENV_SUNLIGHT_STRENGTH: return app.env_sunlight_strength
		case e_value.ENV_SUNLIGHT_SPECULAR_STRENGTH: return app.env_sunlight_specular_strength
		case e_value.ENV_SUNLIGHT_ANGLE: return app.env_sunlight_angle
		case e_value.ENV_TWILIGHT: return app.env_twilight
		case e_value.ENV_SKY_CLOUDS_SHOW: return app.env_sky_clouds_show
		case e_value.ENV_SKY_CLOUDS_SPEED: return app.env_sky_clouds_speed
		case e_value.ENV_SKY_CLOUDS_OFFSET_Y: return app.env_sky_clouds_offset_y
		case e_value.ENV_SKY_CLOUDS_OFFSET_Z: return app.env_sky_clouds_offset_z
		case e_value.ENV_GROUND_SHOW: return app.env_ground_show
		case e_value.ENV_GROUND_SLOT: return app.env_ground_slot
		case e_value.ENV_BIOME: return app.env_biome
		case e_value.ENV_SKY_COLOR: return app.env_sky_color
		case e_value.ENV_SKY_CLOUDS_COLOR: return app.env_sky_clouds_color
		case e_value.ENV_SUNLIGHT_COLOR: return app.env_sunlight_color
		case e_value.ENV_AMBIENT_COLOR: return app.env_ambient_color
		case e_value.ENV_NIGHT_SKY_COLOR: return app.env_night_sky_color
		case e_value.ENV_NIGHT_SKY_CLOUDS_COLOR: return app.env_night_sky_clouds_color
		case e_value.ENV_NIGHT_SKY_STARS_COLOR: return app.env_night_sky_stars_color
		case e_value.ENV_NIGHT_COLOR: return app.env_night_color
		case e_value.ENV_FOG_SHOW: return app.env_fog_show
		case e_value.ENV_FOG_SKY: return app.env_fog_sky
		case e_value.ENV_FOG_CUSTOM_COLOR: return app.env_fog_color_custom
		case e_value.ENV_FOG_COLOR: return app.env_fog_color
		case e_value.ENV_FOG_CUSTOM_OBJECT_COLOR: return app.env_fog_custom_object_color
		case e_value.ENV_FOG_OBJECT_COLOR: return app.env_fog_object_color
		case e_value.ENV_FOG_DISTANCE: return app.env_fog_distance
		case e_value.ENV_FOG_SIZE: return app.env_fog_size
		case e_value.ENV_FOG_HEIGHT: return app.env_fog_height
		case e_value.ENV_WIND: return app.env_wind
		case e_value.ENV_WIND_SPEED: return app.env_wind_speed
		case e_value.ENV_WIND_STRENGTH: return app.env_wind_strength
		case e_value.ENV_WIND_DIRECTION: return app.env_wind_direction
		case e_value.ENV_WIND_DIRECTIONAL_SPEED: return app.env_wind_directional_speed
		case e_value.ENV_WIND_DIRECTIONAL_STRENGTH: return app.env_wind_directional_strength
		case e_value.ENV_TEXTURE_ANI_SPEED: return app.env_texture_animation_speed
		case e_value.ENV_BRIGHTNESS: return app.env_brightness
		case e_value.PATH_OBJ:
		case e_value.IK_TARGET:
		case e_value.IK_TARGET_ANGLE:
		case e_value.POS_TARGET:
		case e_value.ROT_TARGET:
		case e_value.SCALE_TARGET:
		case e_value.COPY_BEND_TARGET:
		case e_value.ATTRACTOR:
		case e_value.TEXTURE_OBJ:
		case e_value.TEXTURE_MATERIAL_OBJ:
		case e_value.TEXTURE_NORMAL_OBJ:
		case e_value.SOUND_OBJ:
		case e_value.TEXT_FONT: return null
		case e_value.COPY_POS_X:
		case e_value.COPY_POS_Y:
		case e_value.COPY_POS_Z:
		case e_value.COPY_POS_CHILD:
		case e_value.COPY_POS_BEND:
		case e_value.COPY_ROT_X:
		case e_value.COPY_ROT_Y:
		case e_value.COPY_ROT_Z:
		case e_value.COPY_ROT_BEND:
		case e_value.COPY_SCALE_X:
		case e_value.COPY_SCALE_Y:
		case e_value.COPY_SCALE_Z:
		case e_value.COPY_BEND_X:
		case e_value.COPY_BEND_Y:
		case e_value.COPY_BEND_Z: return true
		case e_value.COPY_POS_BLEND:
		case e_value.COPY_ROT_BLEND:
		case e_value.COPY_SCALE_BLEND:
		case e_value.COPY_BEND_BLEND: return 1
		case e_value.IK_BLEND:
		case e_value.SOUND_VOLUME:
		case e_value.SOUND_PITCH: return 1
		case e_value.VISIBLE: return true
		case e_value.TEXT: 
		case e_value.ITEM_NAME: return ""
		case e_value.PATH_POINT_SCALE: return 1
		case e_value.TEXT_HALIGN:
		case e_value.TEXT_VALIGN: return "center"
		case e_value.TRANSITION: return "linear"
		case e_value.EASE_IN_Y:
		case e_value.EASE_OUT_X: return 0
		case e_value.EASE_IN_X:
		case e_value.EASE_OUT_Y: return 1
	}
	
	return 0
}
