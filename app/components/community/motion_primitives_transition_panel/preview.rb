# frozen_string_literal: true

module Community
  module MotionPrimitivesTransitionPanel
    class Preview < Poetry::Core::Preview::Base
      TABS = %w[Aesthetics Epistemology Ethics].freeze

      def default = tabs
      def directional = tabs(directional: true, enter_from: "100% 0", exit_to: "-100% 0", blur: "0px")

      private

      def tabs(**options)
        render_component(viewport_class: "overflow-hidden", **options) do |panel|
          TABS.each_with_index do |name, index|
            panel.with_trigger(to: index, class: "rounded-md px-3 py-1 text-sm data-[active=true]:bg-muted") { name }
            panel.with_panel { tag.p(name, class: "py-2 text-sm") }
          end
        end
      end
    end
  end
end
