# frozen_string_literal: true

module Community
  module AstryxComponentTheme
    class Preview < Poetry::Core::Preview::Base
      WARM = {
        "--color-accent" => [ "#D97706", "#FBBF24" ],
        "--color-background-card" => [ "#FFFBEB", "#2A1A05" ],
        "--color-text-primary" => [ "#3B2F15", "#FEF3C7" ],
        "--color-text-secondary" => [ "#92400E", "#FCD34D" ],
        "--color-border" => [ "#FED7AA", "#92400E66" ],
        "--radius-container" => "20px"
      }.freeze

      def default = render_component(tokens: WARM) { |theme| card(theme.helpers) }
      def dark = render_component(tokens: WARM, mode: :dark) { |theme| card(theme.helpers) }

      private

      def card(view)
        view.poetry_card(class: "max-w-sm") do |card|
          card.with_title { "Warm workspace" }
          card.with_description { "Wrap any subtree to apply a theme locally." }
          card.with_footer { view.poetry_button(size: :sm) { "Create project" } }
        end
      end
    end
  end
end
