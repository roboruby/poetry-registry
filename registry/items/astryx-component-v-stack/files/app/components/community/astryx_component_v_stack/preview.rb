# frozen_string_literal: true

module Community
  module AstryxComponentVStack
    class Preview < Poetry::Core::Preview::Base
      TOKEN = "inline-flex h-6 items-center rounded-full bg-secondary px-2 text-xs/5 font-medium text-secondary-foreground"

      def default = render_component(gap: 2) { |stack| tokens(stack.helpers) }
      def padded = render_component(gap: 4, padding: 4, class: "rounded-xl border") { |stack| tokens(stack.helpers) }

      private

      def tokens(view)
        view.safe_join(%w[One Two Three].map { view.tag.span(_1, class: TOKEN) })
      end
    end
  end
end
