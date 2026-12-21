/// shader_color_fog_lights_set()

function shader_color_fog_lights_set()
{
	render_set_uniform_int("uIsGround", 0)
	render_set_uniform_int("uIsSky", 0)
	
	// Colors
	render_set_uniform_int("uColorsExt", 0)
	
	// Lights
	render_set_uniform_vec3("uSunDirection", app.background_sun_direction[X], app.background_sun_direction[Y], app.background_sun_direction[Z])
	// Local lights can illuminate the view from outside it.
	// Keep the sun and test the full influence sphere of each local light.
	if (app.project_render_occlusion)
	{
		var lightdata = array_create(12);
		array_copy(lightdata, 0, app.background_light_data, 0, 12)
		var lightcount = 1
		for (var l = 1; l < app.background_light_amount; l++)
		{
			var off = l * 12
			var radius = max(0, app.background_light_data[off + 3])
			if (frustum_sphere_visible(app.background_light_data[off], app.background_light_data[off + 1], app.background_light_data[off + 2], radius))
			{
				array_copy(lightdata, lightcount * 12, app.background_light_data, off, 12)
				lightcount++
			}
		}
		render_set_uniform_int("uLightAmount", lightcount)
		render_set_uniform("uLightData", lightdata)
	}
	else
	{
		render_set_uniform_int("uLightAmount", app.background_light_amount)
		render_set_uniform("uLightData", app.background_light_data)
	}
	render_set_uniform_color("uAmbientColor", app.background_ambient_color_final, 1)
	render_set_uniform("uEmissive", 0)
	
	render_set_uniform_color("uFallbackColor", render_background ? app.background_sky_color_final : c_black, 1)
	render_set_uniform_int("uTonemapper", render_tonemapper)
	render_set_uniform("uExposure", render_exposure)
	render_set_uniform("uGamma", render_gamma)
}
