# frozen_string_literal: true

module Community
  module MotionPrimitivesDisclosure
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "w-80 rounded-md border px-3") do |disclosure|
          disclosure.with_trigger(class: "w-full py-2 text-sm") { "Show more" }
          tag.p("This demo showcases how to use Disclosure.", class: "pb-3 pt-1 font-mono text-sm")
        end
      end

      def opened
        render_component(open: true, class: "w-80 rounded-md border px-3") do |disclosure|
          disclosure.with_trigger(class: "w-full py-2 text-sm") { "Show less" }
          tag.p("Rendered open by the server.", class: "pb-3 pt-1 font-mono text-sm")
        end
      end
    end
  end
end
