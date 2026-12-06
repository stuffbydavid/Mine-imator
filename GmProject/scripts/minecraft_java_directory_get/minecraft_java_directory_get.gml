/// CppSeparate StringType minecraft_java_directory_get()
/// @desc Returns the default Minecraft Java game directory.

function minecraft_java_directory_get()
{
	return environment_get_variable("APPDATA") + "/.minecraft"
}
