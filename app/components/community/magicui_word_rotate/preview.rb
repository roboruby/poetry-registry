# frozen_string_literal: true

module Community
  module MagicuiWordRotate
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(words: %w[Word Rotate], heading_class: "text-4xl font-bold")
      def slow = render_component(words: %w[Build Ship Learn], duration: 4000, heading_class: "text-2xl font-semibold")
    end
  end
end
