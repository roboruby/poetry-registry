# frozen_string_literal: true

module Community
  module CultUiTextureButton
    class Preview < Poetry::Core::Preview::Base
      def primary = render_component { "Primary" }
      def accent = render_component(variant: :accent) { "Accent" }
      def destructive = render_component(variant: :destructive) { "Destructive" }
      def secondary = render_component(variant: :secondary) { "Secondary" }
      def minimal = render_component(variant: :minimal) { "Minimal" }
      def small = render_component(size: :sm) { "Primary" }
      def large = render_component(size: :lg) { "Primary" }
      def disabled = render_component(variant: :accent, disabled: true) { "Accent" }
      def link = render_component(variant: :secondary, href: "https://example.com") { "Visit" }
    end
  end
end
