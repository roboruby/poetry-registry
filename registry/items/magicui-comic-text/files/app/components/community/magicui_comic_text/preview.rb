# frozen_string_literal: true

module Community
  module MagicuiComicText
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Comic Text" }
      def small = render_component(font_size: 3) { "Pow!" }
    end
  end
end
