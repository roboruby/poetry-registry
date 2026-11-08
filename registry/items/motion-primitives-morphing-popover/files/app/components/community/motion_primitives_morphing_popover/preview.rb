# frozen_string_literal: true

module Community
  module MotionPrimitivesMorphingPopover
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(content_class: "w-64") do |popover|
          popover.with_trigger(variant: :outline) { "Open popover" }
          tag.p("This panel grew out of the button.", class: "p-2 text-sm")
        end
      end

      def opened
        render_component(open: true, content_class: "w-64") do |popover|
          popover.with_trigger(variant: :outline) { "Open popover" }
          tag.p("Rendered open by the server.", class: "p-2 text-sm")
        end
      end
    end
  end
end
