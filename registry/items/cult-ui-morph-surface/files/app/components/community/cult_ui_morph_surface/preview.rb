# frozen_string_literal: true

module Community
  module CultUiMorphSurface
    class Preview < Poetry::Core::Preview::Base
      # The bar at rest, 360 by 44.
      def default
        render_component
      end

      # Rendered open, posting to the app.
      def open_posting
        render_component(open: true, url: "/feedback", trigger_label: "Send Feedback", placeholder: "Share your thoughts...")
      end

      # The bar as wide as its content, opening to 400 by 250.
      def custom_size
        render_component(collapsed_width: "auto", collapsed_height: 48, expanded_width: 400, expanded_height: 250,
                         trigger_label: "Custom Size", placeholder: "This surface is larger...")
      end

      # An icon before the trigger's words, and springs at half speed.
      def icon_and_speed
        render_component(trigger_label: "Help", placeholder: "How can we help you?", animation_speed: 2) do |surface|
          surface.with_trigger_icon { surface.helpers.poetry_icon(name: :"circle-help", class: "size-4") }
        end
      end
    end
  end
end
