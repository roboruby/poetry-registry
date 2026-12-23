# community_tool_ui_weather_widget - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_weather_widget (`tool_ui_weather_widget`)

Class: Community::ToolUiWeatherWidget::Component - BEM block `community-tool_ui_weather_widget`.
- `condition:` (string) - one of clear|partly-cloudy|cloudy|overcast|fog|drizzle|rain|heavy-rain|thunderstorm|snow|sleet|hail|windy, default "clear" - The current condition, such as clear, rain or snow.
- `effects:` (boolean) - default true - Draws the sky, clouds, rain and snow behind the readings; false leaves the plain gradient and loads no scene.
- `forecast:` (any) - default [] - Up to five days, as { label:, condition:, temp_max:, temp_min: } hashes.
- `local_time_of_day:` (float) - The local time as a fraction of the day, 0 to 1.
- `location:` (string) - required - The place's name.
- `precipitation_level:` (symbol) - one of none|light|moderate|heavy - How hard the scene's rain falls: light, moderate or heavy; none, or not given, keeps the condition's own.
- `quality:` (symbol) - one of auto|low|medium|high, default "auto" - The scene's resolution: low, medium, high, or auto for the device's.
- `temp_max:` (float) - required - Today's high.
- `temp_min:` (float) - required - Today's low.
- `temperature:` (float) - required - The current temperature.
- `time_bucket:` (integer) - The local time as a two-hour bucket, 0 (midnight) to 11.
- `unit:` (symbol) - one of fahrenheit|celsius, default "fahrenheit" - The temperature unit: fahrenheit or celsius.
- `updated_at:` (any) - When the reading was taken, a Time or ISO 8601 string; its UTC hour sets the time of day when neither of the above is given.
- `visibility:` (float) - How far one can see, which hazes the scene (10 and over is clear, under 5 hazy).
- `wind_speed:` (float) - The wind speed, which speeds the scene's clouds and slants its rain and snow (10 is a breeze, 25 and over strong).
- PART `tool-ui-weather-widget` - The article root
- PART `tool-ui-weather-widget-card` - The 4:3 size container holding the scene and the readings
- PART `tool-ui-weather-widget-scene` - The still sky in CSS (sun or moon, clouds, rain or snow): the island's shell, under its WebGL2 scene
- PART `tool-ui-weather-widget-current` - The place, temperature and high and low
- PART `tool-ui-weather-widget-forecast` - The glass forecast strip
- WIRING root: `community--tool-ui-weather-widget` registers; actions track on pointermove, clear on pointerleave
- WIRING strip: `community--tool-ui-weather-widget` targets strip
- WIRING glass: `community--tool-ui-weather-widget` targets glass
- RULE: condition: and each forecast day's condition: is one of clear, partly-cloudy, cloudy, overcast, fog, drizzle, rain, heavy-rain, thunderstorm, snow, sleet, hail, windy.
- RULE: forecast: is up to five { label:, condition:, temp_max:, temp_min: } hashes; the first is today.
- RULE: The time of day comes from time_bucket: (0 to 11, two hours each from midnight), else local_time_of_day: (0 to 1), else updated_at:'s UTC hour, else noon.
