# frozen_string_literal: true

module Community
  module CultUiHaloSearch
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def form
        render_component(url: "/search", frame: "results", value: "turbo streams")
      end

      def loading
        render_component(loading: true, value: "stimulus outlets", loading_stagger: 0.044, loading_char_duration: 0.42)
      end

      def translucent
        render_component(translucent: true, placeholder: "Search docs, APIs, or ask a question…", loading_timeout: 4.8)
      end

      def disabled
        render_component(disabled: true, value: "archived")
      end
    end
  end
end
