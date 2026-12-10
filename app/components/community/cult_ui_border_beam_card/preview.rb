# frozen_string_literal: true

module Community
  module CultUiBorderBeamCard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |card|
          card.with_title { "Border beam card" }
          card.with_description { "A beam of light travelling round the card." }
          "Body content sits in the card's body."
        end
      end

      def line
        render_component(beam_size: :line) do |card|
          card.with_title { "Line beam" }
          "A glow running along the bottom edge."
        end
      end

      def small = render_component(size: :sm, beam_size: :sm, color_variant: :ocean) { "A denser card." }
      def mono = render_component(color_variant: :mono, static_colors: true) { "Mono" }
      def inactive = render_component(active: false) { "Beam off" }
    end
  end
end
