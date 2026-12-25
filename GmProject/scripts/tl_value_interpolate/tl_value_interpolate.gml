/// @arg valueid
/// @arg percent
/// @arg valuestart
/// @arg valueend
/// CppGen variant valuestart
/// CppGen variant valueend
/// CppGen ConstRef valuestart
/// CppGen ConstRef valueend

function tl_value_interpolate(valueid, p, valuestart, valueend)
{
	switch (valueid)
	{
		case e_value.RGB_ADD:
		case e_value.RGB_SUB:
		case e_value.RGB_MUL:
		case e_value.HSB_ADD:
		case e_value.HSB_SUB:
		case e_value.HSB_MUL:
		case e_value.MIX_COLOR:
		case e_value.GLOW_COLOR:
		case e_value.SUBSURFACE_COLOR:
		case e_value.LIGHT_COLOR:
		case e_value.CAM_FX_BLOOM_BLEND:
		case e_value.CAM_FX_COLOR_BURN:
		case e_value.CAM_FX_VIGNETTE_COLOR:
		case e_value.ENV_SKY_COLOR:
		case e_value.ENV_SKY_CLOUDS_COLOR:
		case e_value.ENV_SUNLIGHT_COLOR:
		case e_value.ENV_AMBIENT_COLOR:
		case e_value.ENV_NIGHT_SKY_COLOR:
		case e_value.ENV_NIGHT_SKY_CLOUDS_COLOR:
		case e_value.ENV_NIGHT_SKY_STARS_COLOR:
		case e_value.ENV_NIGHT_COLOR:
		case e_value.ENV_GRASS_COLOR:
		case e_value.ENV_FOLIAGE_COLOR:
		case e_value.ENV_DRY_FOLIAGE_COLOR:
		case e_value.ENV_WATER_COLOR:
		case e_value.ENV_LEAVES_OAK_COLOR:
		case e_value.ENV_LEAVES_SPRUCE_COLOR:
		case e_value.ENV_LEAVES_BIRCH_COLOR:
		case e_value.ENV_LEAVES_JUNGLE_COLOR:
		case e_value.ENV_LEAVES_ACACIA_COLOR:
		case e_value.ENV_LEAVES_DARK_OAK_COLOR:
		case e_value.ENV_LEAVES_MANGROVE_COLOR:
		case e_value.ENV_FOG_COLOR:
		case e_value.ENV_FOG_OBJECT_COLOR:
		case e_value.TEXT_OUTLINE_COLOR: return merge_color(valuestart, valueend, clamp(p, 0, 1)) // Color mix
		case e_value.CAM_WIDTH:
		case e_value.CAM_HEIGHT:
		case e_value.CAM_FX_BLADE_AMOUNT:
		case e_value.ITEM_SLOT: return floor(valuestart + p * (valueend - valuestart)) // No decimals
		case e_value.SPAWN:
		case e_value.FREEZE:
		case e_value.CLEAR:
		case e_value.CUSTOM_SEED:
		case e_value.SEED:
		case e_value.PATH_OBJ:
		case e_value.IK_TARGET:
		case e_value.IK_TARGET_ANGLE:
		case e_value.POS_TARGET:
		case e_value.ROT_TARGET:
		case e_value.SCALE_TARGET:
		case e_value.COPY_BEND_TARGET:
		case e_value.ATTRACTOR:
		case e_value.CAM_SIZE_USE_PROJECT:
		case e_value.CAM_SIZE_KEEP_ASPECT_RATIO:
		case e_value.CAM_ROTATE:
		case e_value.CAM_FX_TONEMAPPER:
		case e_value.CAM_FX_SHAKE_MODE:
		case e_value.CAM_FX_DOF_FRINGE:
		case e_value.CAM_FX_LENS_DIRT_BLOOM:
		case e_value.CAM_FX_LENS_DIRT_GLOW:
		case e_value.CAM_FX_CA_DISTORT_CHANNELS:
		case e_value.CAM_FX_DISTORT_REPEAT:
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
		case e_value.COPY_BEND_Z:
		case e_value.ENV_IMAGE_SHOW:
		case e_value.ENV_SKY_MOON_PHASE:
		case e_value.ENV_TWILIGHT:
		case e_value.ENV_SKY_CLOUDS_SHOW:
		case e_value.ENV_GROUND_SHOW:
		case e_value.ENV_GROUND_SLOT:
		case e_value.ENV_BIOME:
		case e_value.ENV_FOG_SHOW:
		case e_value.ENV_WIND:
		case e_value.VISIBLE:
		case e_value.TEXTURE_OBJ:
		case e_value.TEXTURE_MATERIAL_OBJ:
		case e_value.TEXTURE_NORMAL_OBJ:
		case e_value.SOUND_OBJ:
		case e_value.SOUND_VOLUME:
		case e_value.SOUND_PITCH:
		case e_value.SOUND_START:
		case e_value.SOUND_END:
		case e_value.TEXT:
		case e_value.TEXT_FONT:
		case e_value.TEXT_HALIGN:
		case e_value.TEXT_VALIGN:
		case e_value.TEXT_CUSTOM_ALIGNMENT:
		case e_value.TEXT_OUTLINE:
		case e_value.TEXT_CUSTOM_OUTLINE:
		case e_value.CUSTOM_ITEM_SLOT:
		case e_value.TRANSITION:
		case e_value.EASE_IN_X:
		case e_value.EASE_IN_Y:
		case e_value.EASE_OUT_X:
		case e_value.EASE_OUT_Y: return valuestart // No interpolation
	}
	
	return valuestart + p * (valueend - valuestart)
}
