# frozen_string_literal: true

module Community
  module LiquidGlassToast
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(id: "toaster-default", title: "Notifications")

      # Two toasts the server rendered, piled at the top right.
      def pile
        render_component(id: "toaster-pile", title: "Notifications") do
          embed(news("Message sent", "To the whole design team")) + embed(news("Event created", "Friday, June 12 at 10:00"))
        end
      end

      # Always a list, at the bottom of the screen in the middle, in other words.
      def expanded
        render_component(id: "toaster-expanded", side: :bottom, align: :center, expanded: true, title: "Messages",
                         labels: { clear: "Clear all" }) do
          embed(news("Hollis Grant", "Can you review the draft before noon?")) +
            embed(news("Inès Moreau", "The invoice went out this morning."))
        end
      end

      # The page stays still, and the glass is less tinted.
      def still = render_component(id: "toaster-still", side: :top, align: :start, gather: false, tint: 0.4, offset: 24)

      private

      # A toast that stays until it is closed, with an action.
      def news(title, description)
        Poetry::Ui::Toast::Component.new(duration: 0).tap do |toast|
          toast.with_title { title }
          toast.with_description { description }
          toast.with_action { "Open" }
        end
      end
    end
  end
end
