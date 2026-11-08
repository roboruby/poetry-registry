# frozen_string_literal: true

module Community
  module MagicuiOrbitingCircles
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(icon_size: 40, class: "relative h-96") do |orbit|
          %i[message-circle notebook-pen sparkles hard-drive message-circle].each do |name|
            orbit.with_item { embed(Poetry::Ui::Icon::Component.new(name: name, class: "size-full")) }
          end
        end
      end

      def reversed_without_path
        render_component(radius: 100, reverse: true, speed: 2, path: false, class: "relative h-64") do |orbit|
          %i[message-circle notebook-pen sparkles hard-drive].each do |name|
            orbit.with_item { embed(Poetry::Ui::Icon::Component.new(name: name, class: "size-full")) }
          end
        end
      end
    end
  end
end
