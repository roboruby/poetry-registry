# frozen_string_literal: true

module Community
  module AstryxComponentOverlay
    class Preview < Poetry::Core::Preview::Base
      def default = overlay(show_on: :always)
      def hover = overlay(show_on: :hover, align: :center)
      def bottom = overlay(show_on: :always, position: :bottom, align: :start)

      private

      def overlay(**options)
        render_component(class: "w-80", **options) do |overlay|
          overlay.with_overlay { overlay.helpers.tag.span("Quick view", class: "text-xs font-bold") }
          overlay.helpers.tag.div("Media", class: "flex aspect-video items-center justify-center rounded-xl bg-muted")
        end
      end
    end
  end
end
