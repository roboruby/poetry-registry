# frozen_string_literal: true

module Community
  module CultUiHaloBadge
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "New" }
      def live = render_component(live: true, variant: :outline) { "Live" }
      def count = render_component(variant: :secondary, tabular_nums: true) { "7" }
      def destructive = render_component(variant: :destructive) { "Action" }
      def ghost = render_component(variant: :ghost) { "Static label" }
      def solid = render_component(translucent: false, interactive: false) { "Solid" }
    end
  end
end
