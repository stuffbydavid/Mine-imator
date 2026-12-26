function render_time_sample(owner, timespan, sample)
{
	// Preview samples start at the center and converge progressively
	var isviewport, phase;
	isviewport = (owner = view_main || owner = view_second)
	phase = isviewport ? frac(halton(sample + 1, 5) + 0.3) : (sample + 0.5) / project_render_samples

	return render_time_sample_begin(owner, timespan * (phase - 0.5))
}
