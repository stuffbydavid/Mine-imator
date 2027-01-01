/// @desc Returns the duration of one rendered frame in timeline frames.

function render_frame_interval(owner)
{
	return (owner = "movie" ? project_tempo / exportmovie_framespersecond : 1)
}
