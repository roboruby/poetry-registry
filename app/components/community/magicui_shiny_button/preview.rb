# frozen_string_literal: true

module Community
  module MagicuiShinyButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Shiny Button" }
      def submit = render_component(type: :submit) { "Subscribe" }
      def disabled = render_component(disabled: true) { "Sold out" }
    end
  end
end
