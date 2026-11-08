# frozen_string_literal: true

module Community
  module MagicuiScrollBasedVelocity
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "text-4xl font-bold tracking-[-0.02em]") do |velocity|
          velocity.with_row(base_velocity: 20) { tag.span("Velocity Scroll", class: "px-2") }
          velocity.with_row(base_velocity: 20, direction: -1) { tag.span("Velocity Scroll", class: "px-2") }
        end
      end

      def steady
        render_component(class: "text-2xl font-semibold") do |velocity|
          velocity.with_row(base_velocity: 5, scroll_reactivity: false) { tag.span("Steady, whatever the scroll does.", class: "px-4") }
        end
      end
    end
  end
end
