# frozen_string_literal: true

module Community
  module MagicuiHighlighter
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "text stand out" }
      def underline = render_component(action: :underline) { "Magic UI Highlighter" }
      def circle = render_component(action: :circle, stroke_width: 2) { "circled" }
      def on_scroll = render_component(action: :box, in_view: true) { "when it scrolls into view" }
    end
  end
end
