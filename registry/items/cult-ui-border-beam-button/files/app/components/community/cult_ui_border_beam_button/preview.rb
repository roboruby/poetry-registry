# frozen_string_literal: true

module Community
  module CultUiBorderBeamButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(variant: :outline) { "Continue" }
      def md = render_component(variant: :outline, beam_size: :md) { "Medium beam" }
      def line = render_component(variant: :outline, beam_size: :line) { "Line beam" }
      def ocean = render_component(variant: :secondary, color_variant: :ocean) { "Ocean" }
      def inactive = render_component(variant: :outline, active: false) { "Beam off" }
    end
  end
end
