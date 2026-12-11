# frozen_string_literal: true

module Community
  module CultUiNeumorphEyebrow
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "A milestone in scraping" }
      def primary = render_component(intent: :primary) { "Primary variant" }
      def secondary = render_component(intent: :secondary) { "Secondary variant" }
    end
  end
end
