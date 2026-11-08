# frozen_string_literal: true

module Community
  module MotionPrimitivesDock
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |dock|
          { "Home" => :house, "Products" => :package, "Activity" => :activity, "Email" => :mail }.each do |name, icon|
            dock.with_item(label: name) { embed(Poetry::Ui::Icon::Component.new(name: icon)) }
          end
        end
      end
    end
  end
end
