# frozen_string_literal: true

module Community
  module ToolUiWeatherWidget
    class Preview < Poetry::Core::Preview::Base
      FORECAST = [
        { label: "Today", condition: "partly-cloudy", temp_max: 68, temp_min: 54 },
        { label: "Mon", condition: "clear", temp_max: 71, temp_min: 55 },
        { label: "Tue", condition: "cloudy", temp_max: 66, temp_min: 53 },
        { label: "Wed", condition: "rain", temp_max: 61, temp_min: 50 },
        { label: "Thu", condition: "drizzle", temp_max: 63, temp_min: 51 }
      ].freeze

      def default
        render_component(location: "San Francisco", condition: "partly-cloudy", temperature: 64, temp_max: 68, temp_min: 54,
          local_time_of_day: 0.5, forecast: FORECAST)
      end

      def night_rain
        render_component(location: "Seattle", condition: "rain", temperature: 48, temp_max: 52, temp_min: 44,
          time_bucket: 0, forecast: FORECAST)
      end
    end
  end
end
