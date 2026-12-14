# frozen_string_literal: true

module Community
  module KiboUiDialogStack
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |stack|
          stack.with_trigger(variant: :outline) { "Show me" }
          panels(stack)
        end
      end

      def clickable
        render_component(clickable: true) do |stack|
          stack.with_trigger(variant: :outline) { "Show me" }
          panels(stack)
        end
      end

      private

      def panels(stack)
        stack.with_panel(title: "I'm the first dialog", description: "With a fancy description") { stack.next_button }
        stack.with_panel(title: "I'm the second dialog", description: "With a fancy description") do
          stack.previous_button + stack.next_button
        end
        stack.with_panel(title: "I'm the third dialog", description: "With a fancy description") { stack.previous_button }
      end
    end
  end
end
