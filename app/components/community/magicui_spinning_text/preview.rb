# frozen_string_literal: true

module Community
  module MagicuiSpinningText
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(text: "learn more • read the docs • ", class: "size-40")
      def reverse = render_component(text: "learn more • read the docs • ", reverse: true, duration: 20, class: "size-40")
    end
  end
end
