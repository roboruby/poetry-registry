# frozen_string_literal: true

module Community
  module ToolUiWeatherWidget
    # A weather card for an assistant's answer: the place, the temperature
    # with its high and low, and up to five days of forecast on a glass
    # strip, over a sky drawn for the condition and the time of day (dawn,
    # noon, dusk or midnight). The scene picks light or dark text the way
    # the original does; the strip glows at its edge where the pointer
    # comes near it. Built on a 4:3 size container: the strip shows from
    # 245px tall and its icons from 280px.
    #
    # The sky is a poetry-island running the original's own WebGL2 scene
    # (community/islands/tool_ui_weather_widget), fed the condition, wind,
    # precipitation, visibility, time and quality. Its shell is a still sky
    # drawn in CSS, which is also what shows under reduced motion, without
    # WebGL2 or JavaScript, and when the scene cannot load.
    #
    # Adapted from tool-ui's weather-widget (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Today in San Francisco
    #   <%= tool_ui_weather_widget(location: "San Francisco", condition: "partly-cloudy", temperature: 64,
    #                              temp_max: 68, temp_min: 54, updated_at: "2026-11-08T12:00:00Z",
    #                              forecast: [{ label: "Today", condition: "partly-cloudy", temp_max: 68, temp_min: 54 }]) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_weather_widget

      CONTROLLER = :"community--tool-ui-weather-widget"

      # The island's module, under the community/* pin poetry:add writes.
      ISLAND = "community/islands/tool_ui_weather_widget"

      PRECIPITATION = %i[none light moderate heavy].freeze
      QUALITIES = %i[auto low medium high].freeze

      # The lucide icon for each condition.
      ICONS = {
        "clear" => :sun, "partly-cloudy" => :"cloud-sun", "cloudy" => :cloud, "overcast" => :cloud,
        "fog" => :"cloud-fog", "drizzle" => :"cloud-drizzle", "rain" => :"cloud-rain", "heavy-rain" => :"cloud-rain",
        "thunderstorm" => :"cloud-lightning", "snow" => :snowflake, "sleet" => :"cloud-hail", "hail" => :"cloud-hail",
        "windy" => :wind
      }.freeze

      # How much each condition dims the scene's daylight.
      BRIGHTNESS = {
        "clear" => 1, "partly-cloudy" => 0.9, "cloudy" => 0.8, "overcast" => 0.65, "fog" => 0.7, "drizzle" => 0.7,
        "rain" => 0.6, "heavy-rain" => 0.45, "thunderstorm" => 0.3, "snow" => 0.8, "sleet" => 0.65, "hail" => 0.5,
        "windy" => 0.9
      }.freeze

      # Cloud cover, cloud darkness, rain and snow for each condition, from the original's presets.
      WEATHER = {
        "clear" => [ 0.1, 0, 0, 0 ], "partly-cloudy" => [ 0.4, 0.1, 0, 0 ], "cloudy" => [ 0.7, 0.2, 0, 0 ],
        "overcast" => [ 0.95, 0.35, 0, 0 ], "fog" => [ 0.6, 0.15, 0, 0 ], "drizzle" => [ 0.75, 0.3, 0.25, 0 ],
        "rain" => [ 0.85, 0.4, 0.6, 0 ], "heavy-rain" => [ 0.95, 0.55, 1, 0 ], "thunderstorm" => [ 1, 0.7, 1, 0 ],
        "snow" => [ 0.7, 0.2, 0, 0.7 ], "sleet" => [ 0.8, 0.35, 0.5, 0.3 ], "hail" => [ 0.9, 0.5, 0.7, 0.3 ],
        "windy" => [ 0.5, 0.1, 0, 0 ]
      }.freeze

      # The four times of day the scene snaps to, in the order the original weighs them.
      CHECKPOINTS = { dawn: 0.25, noon: 0.5, dusk: 0.75, midnight: 0.0 }.freeze

      AGENT_RULES = [
        "condition: and each forecast day's condition: is one of #{ICONS.keys.join(", ")}.",
        "forecast: is up to five { label:, condition:, temp_max:, temp_min: } hashes; the first is today.",
        "The time of day comes from time_bucket: (0 to 11, two hours each from midnight), else local_time_of_day: (0 to 1), else updated_at:'s UTC hour, else noon."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :track, on: :pointermove
            action :clear, on: :pointerleave
          end
        end
        on :strip do
          controller(CONTROLLER) { target :strip }
        end
        on :glass do
          controller(CONTROLLER) { target :glass }
        end
      end

      option :location, :string, required: true, doc: "The place's name."
      option :condition, :string, default: "clear", doc: "The current condition, such as clear, rain or snow."
      option :temperature, :float, required: true, doc: "The current temperature."
      option :temp_max, :float, required: true, doc: "Today's high."
      option :temp_min, :float, required: true, doc: "Today's low."
      option :forecast, ActiveModel::Type::Value.new, default: [], doc: "Up to five days, as { label:, condition:, temp_max:, temp_min: } hashes."
      option :unit, :symbol, default: :fahrenheit, doc: "The temperature unit: fahrenheit or celsius."
      option :time_bucket, :integer, doc: "The local time as a two-hour bucket, 0 (midnight) to 11."
      option :local_time_of_day, :float, doc: "The local time as a fraction of the day, 0 to 1."
      option :updated_at, ActiveModel::Type::Value.new, doc: "When the reading was taken, a Time or ISO 8601 string; its UTC hour sets the time of day when neither of the above is given."
      option :wind_speed, :float, doc: "The wind speed, which speeds the scene's clouds and slants its rain and snow (10 is a breeze, 25 and over strong)."
      option :precipitation_level, :symbol, doc: "How hard the scene's rain falls: light, moderate or heavy; none, or not given, keeps the condition's own."
      option :visibility, :float, doc: "How far one can see, which hazes the scene (10 and over is clear, under 5 hazy)."
      option :quality, :symbol, default: :auto, doc: "The scene's resolution: low, medium, high, or auto for the device's."
      option :effects, :boolean, default: true, doc: "Draws the sky, clouds, rain and snow behind the readings; false leaves the plain gradient and loads no scene."

      validates :condition, inclusion: { in: ICONS.keys }
      validates :unit, inclusion: { in: %i[fahrenheit celsius] }
      validates :precipitation_level, inclusion: { in: PRECIPITATION }, allow_nil: true
      validates :quality, inclusion: { in: QUALITIES }

      part "tool-ui-weather-widget", "The article root"
      part "tool-ui-weather-widget-card", "The 4:3 size container holding the scene and the readings"
      part "tool-ui-weather-widget-scene", "The still sky in CSS (sun or moon, clouds, rain or snow): the island's shell, under its WebGL2 scene"
      part "tool-ui-weather-widget-current", "The place, temperature and high and low"
      part "tool-ui-weather-widget-forecast", "The glass forecast strip"

      private

      def icon_for(code) = ICONS.fetch(code.to_s, :cloud)

      def days
        Array(forecast).first(5).map do |day|
          day = day.to_h.transform_keys { _1.to_s.underscore }
          { label: day["label"].to_s, condition: day["condition"] || day["condition_code"], temp_max: day["temp_max"].to_f.round, temp_min: day["temp_min"].to_f.round }
        end
      end

      def unit_symbol = unit == :celsius ? "C" : "F"
      def spoken_unit = unit == :celsius ? "Celsius" : "Fahrenheit"

      # The time of day, 0 to 1, snapped to the nearest checkpoint as the original does.
      def time_of_day
        @time_of_day ||= CHECKPOINTS.fetch(checkpoint(raw_time_of_day))
      end

      def raw_time_of_day
        return (((time_bucket.floor % 12) + 0.5) / 12.0) if time_bucket
        return local_time_of_day % 1 if local_time_of_day

        stamp ? (stamp.utc.hour + (stamp.utc.min / 60.0)) / 24.0 : 0.5
      end

      # updated_at: as a Time, or nil when it is absent or not ISO 8601.
      def stamp
        return @stamp if defined?(@stamp)

        @stamp = updated_at.respond_to?(:utc) ? updated_at : (Time.iso8601(updated_at.to_s) if updated_at.present?)
      rescue ArgumentError
        @stamp = nil
      end

      # What the scene mounts with, in the original's names: it resolves and
      # snaps the time as the server does above, and reads the moon's phase
      # from updatedAt.
      def island_props
        { conditionCode: condition, windSpeed: wind_speed, precipitationLevel: precipitation_level&.to_s, visibility:,
          time: { timeBucket: time_bucket, localTimeOfDay: local_time_of_day }.compact.presence,
          updatedAt: stamp&.utc&.iso8601, effects: { quality: quality.to_s } }.compact
      end

      # The nearest checkpoint around the clock; midnight wins a tie.
      def checkpoint(value)
        best = :noon
        distance = Float::INFINITY
        CHECKPOINTS.each do |name, at|
          gap = (value - at).abs
          gap = 1 - gap if gap > 0.5
          tie = (gap - distance).abs <= Float::EPSILON
          (best, distance = name, gap) if gap < distance || (tie && name == :midnight)
        end
        best
      end

      def phase = CHECKPOINTS.key(time_of_day)

      # Daylight, 0 to 1, dimmed by the condition.
      def brightness
        hours = time_of_day * 24
        cycle = if hours < 6 then -1 + (hours / 6)
        elsif hours < 12 then (hours - 6) / 6
        elsif hours < 18 then 1 - ((hours - 12) / 6)
        else -(hours - 18) / 6
        end
        light = cycle.negative? ? 0.05 + ((1 + cycle) * 0.1) : 0.15 + (cycle * 0.85)
        (light * BRIGHTNESS.fetch(condition, 1)).clamp(0, 1)
      end

      def scene = brightness > 0.45 ? "light" : "dark"
      def dark? = scene == "dark"

      def peak
        noon = (time_of_day - 0.5).abs
        midnight = [ time_of_day, 1 - time_of_day ].min
        [ 0, 1 - ([ noon, midnight ].min * 4) ].max
      end

      # The glass strip's white tint, thinner toward noon and midnight, as the original computes it.
      def strip_style
        "background-color: rgb(255 255 255 / #{(0.04 * (1 - (peak * 0.7))).round(4)})"
      end

      def day_style
        dawn = time_of_day > 0.1 && time_of_day < 0.4 ? 1 - ((time_of_day - 0.25).abs * 4) : 0
        "text-shadow: 0 0.5px 1px rgb(0 0 0 / #{(dawn * 0.4).round(2)})" if dawn.positive?
      end

      def weather = WEATHER.fetch(condition, WEATHER["clear"])

      def scene_style
        cover, darkness, rain, snow = weather
        shade = (255 * (1 - (darkness * 0.75)) * (dark? ? 0.55 : 1)).round
        "--community-tool-ui-weather-widget-cover: #{cover}; --community-tool-ui-weather-widget-cloud: rgb(#{shade} #{shade} #{shade}); " \
          "--community-tool-ui-weather-widget-rain: #{rain}; --community-tool-ui-weather-widget-snow: #{snow}"
      end

      def rain? = weather[2].positive?
      def snow? = weather[3].positive?
    end
  end
end
