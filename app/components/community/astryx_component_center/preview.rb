# frozen_string_literal: true

module Community
  module AstryxComponentCenter
    class Preview < Poetry::Core::Preview::Base
      BOX = "h-40 w-full rounded-xl border border-dashed border-border"

      def default = render_component(class: BOX) { |center| label(center.helpers, "Centered") }
      def horizontal = render_component(axis: :horizontal, class: BOX) { |center| label(center.helpers, "Horizontal") }
      def vertical = render_component(axis: :vertical, class: BOX) { |center| label(center.helpers, "Vertical") }

      private

      def label(view, text) = view.tag.span(text, class: "text-sm font-medium")
    end
  end
end
