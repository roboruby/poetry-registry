# frozen_string_literal: true

module Community
  module AstryxComponentAppShell
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(variant: :surface, mobile_nav: false, content_padding: 6, class: "h-64 min-h-0") do |shell|
          page(shell.helpers, "Page content", "Main fills the shell and scrolls on its own.")
        end
      end

      def wash
        render_component(variant: :wash, mobile_nav: false, content_padding: 4, class: "h-64 min-h-0") do |shell|
          page(shell.helpers, "On the wash", "Every region shares the wash.")
        end
      end

      private

      def page(view, title, text)
        view.safe_join([ view.tag.h3(title, class: "text-base font-semibold"), view.tag.p(text, class: "mt-2 text-sm") ])
      end
    end
  end
end
