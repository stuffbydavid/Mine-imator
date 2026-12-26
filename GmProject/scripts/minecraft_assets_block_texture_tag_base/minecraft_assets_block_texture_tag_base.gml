/// @desc Returns a texture name without a trailing render tag, if it has one.
/// @arg texturename
/// @arg tag

function minecraft_assets_block_texture_tag_base(texname, tag)
{
	var taglen, namelen, tagstart;
	taglen = string_length(tag)
	namelen = string_length(texname)
	if (namelen <= taglen)
		return undefined

	tagstart = namelen - taglen + 1
	if (string_copy(texname, tagstart, taglen) != tag)
		return undefined

	return string_delete(texname, tagstart, taglen)
}
