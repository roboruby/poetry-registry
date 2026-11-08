# frozen_string_literal: true

module Community
  module MotionPrimitivesAccordion
    class Preview < Poetry::Core::Preview::Base
      SECTIONS = [
        [ "getting-started", "Getting Started", "Discover the fundamental concepts of Motion-Primitives." ],
        [ "animation-properties", "Animation Properties", "Explore the properties that shape each animation." ],
        [ "advanced-usage", "Advanced Usage", "Combine components into richer interactions." ]
      ].freeze

      def default
        render_component(open: "getting-started") do |accordion|
          SECTIONS.each { |value, title, body| accordion.with_item(value: value, title: title) { body } }
        end
      end

      def scale
        render_component(effect: :scale) do |accordion|
          SECTIONS.each { |value, title, body| accordion.with_item(value: value, title: title) { body } }
        end
      end
    end
  end
end
