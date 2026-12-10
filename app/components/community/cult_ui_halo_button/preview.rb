# frozen_string_literal: true

module Community
  module CultUiHaloButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Continue" }
      def solid = render_component(translucent: false) { "Solid surface" }
      def loading = render_component(loading: true, loading_text: "Processing…") { "Save" }
      def plain_label = render_component(stagger_label: false) { "Continue" }
    end
  end
end
