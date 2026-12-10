# frozen_string_literal: true

module Community
  module AstryxComponentStack
    class Preview < Poetry::Core::Preview::Base
      TOKEN = "inline-flex h-6 items-center rounded-sm bg-secondary px-2 text-xs/5 font-medium text-secondary-foreground"

      def default = render_component(gap: 2) { |stack| tokens(stack.helpers, "Vertical") }
      def horizontal = render_component(direction: :horizontal, gap: 2, v_align: :center) { |stack| tokens(stack.helpers, "Horizontal") }
      def padded = render_component(direction: :horizontal, justify: :between, padding: 4, class: "w-full rounded-xl border") { |stack| tokens(stack.helpers, "Item") }

      private

      def tokens(view, label)
        view.safe_join(Array.new(3) { view.tag.span(label, class: TOKEN) })
      end
    end
  end
end
