# frozen_string_literal: true

module Community
  module AstryxComponentTimer
    class Preview < Poetry::Core::Preview::Base
      NOW = 3_756_000

      def default = render_component(start_time: 0, now: NOW, live: false)
      def clock = render_component(start_time: 0, now: NOW, time_format: :clock, live: false, type: :body, color: :primary)
      def emphasized = render_component(start_time: 0, now: 128_000, live: false, type: :body, size: :xl, color: :primary, weight: :semibold)
    end
  end
end
