# frozen_string_literal: true

module Community
  module CultUiPromptComposer
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(attach: true)
      end

      def posting
        render_component(url: "/messages", value: "Summarise this thread in three bullets.")
      end

      def loading
        render_component(attach: true, loading: true, value: "Summarise this thread in three bullets.",
                         loading_stagger: 0.044, loading_char_duration: 0.42)
      end

      def translucent
        render_component(translucent: true, placeholder: "Ask anything…")
      end

      def disabled
        render_component(attach: true, disabled: true, auto_grow: false, rows: 3, max_height: 160)
      end
    end
  end
end
