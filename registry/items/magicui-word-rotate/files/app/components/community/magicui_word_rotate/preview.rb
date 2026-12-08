# frozen_string_literal: true

module Community
  module MagicuiWordRotate
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(words: %w[Word Rotate], heading_class: "text-4xl font-bold")
      def slow = render_component(words: %w[Build Ship Learn], duration: 4000, heading_class: "text-2xl font-semibold")

      def sideways
        render_component(words: %w[Build Ship Learn], heading_class: "text-2xl font-semibold",
                         motion_props: { initial: { opacity: 0, x: -40 }, animate: { opacity: 1, x: 0 },
                                         exit: { opacity: 0, x: 40 }, transition: { duration: 0.4, delay: 0, ease: "easeInOut" } })
      end
    end
  end
end
