# frozen_string_literal: true

module Community
  module MagicuiDiaTextReveal
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(text: "Dia Text Reveal")
      def rotating = render_component(text: %w[faster smarter calmer], repeat: true)
      def fixed_width = render_component(text: %w[faster smarter calmer], repeat: true, fixed_width: true)
      def on_load = render_component(text: "Sweeps on load", start_on_view: false, delay: 0.3)
    end
  end
end
