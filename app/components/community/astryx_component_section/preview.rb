# frozen_string_literal: true

module Community
  module AstryxComponentSection
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(padding: 5) { |section| group(section.helpers, "Account", "Manage your profile, email, and password.") }
      def muted = render_component(variant: :muted, padding: 5) { |section| group(section.helpers, "Wash", "Calls attention to one region.") }
      def dividers = render_component(padding: 5, dividers: %i[top bottom]) { |section| group(section.helpers, "Notifications", "Choose what updates you receive and how.") }

      private

      def group(view, title, text)
        view.tag.div(class: "flex flex-col gap-1") do
          view.safe_join([ view.tag.h4(title, class: "text-sm font-semibold"), view.tag.p(text, class: "text-sm text-muted-foreground") ])
        end
      end
    end
  end
end
