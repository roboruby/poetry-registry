# frozen_string_literal: true

module Community
  module CultUiNeumorphButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Default" }
      def primary = render_component(intent: :primary) { "Primary" }
      def secondary = render_component(intent: :secondary) { "Secondary" }
      def danger = render_component(intent: :danger) { "Danger" }
      def small = render_component(size: :small) { "Small" }
      def large = render_component(size: :large) { "Large" }
      def full_width = render_component(full_width: true) { "Full Width" }
      def disabled = render_component(intent: :primary, disabled: true) { "Disabled Primary" }
      def loading = render_component(intent: :primary, loading: true) { "Loading..." }
      def link = render_component(intent: :secondary, href: "https://example.com") { "Visit" }
    end
  end
end
