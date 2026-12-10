# frozen_string_literal: true

module Community
  module CultUiHaloCard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Minimal card") do |card|
          card.with_title { "Minimal layout" }
          card.with_description { "Title and description only, on the same rim." }
        end
      end

      def with_actions
        render_component(label: "Invite") do |card|
          card.with_title { "Invite your team" }
          card.with_description { "They join with their own sign-in." }
          card.with_footer(class: "justify-between") do
            card.button(variant: :secondary) { "Cancel" } + card.button { "Send invites" }
          end
          "Three seats left on this plan."
        end
      end

      def solid = render_component(label: "Plan", translucent: false, padding: :lg) { |card| card.with_title { "Solid surface" } }
      def at_rest = render_component(label: "Plan", interactive: false) { |card| card.with_title { "No hover state" } }
    end
  end
end
