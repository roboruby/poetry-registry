# frozen_string_literal: true

module Community
  module AstryxComponentResizeHandle
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(controls: "resize-handle-preview-region", default_size: 200, min_size: 120, max_size: 320,
                         label: "Resize sidebar")
      end

      def divider_hidden_pill
        render_component(controls: "resize-handle-preview-region", divider: true, always_visible: false,
                         collapsible: true, label: "Resize sidebar")
      end

      def vertical
        render_component(controls: "resize-handle-preview-region", direction: :vertical, reversed: true, divider: true,
                         default_size: 120, min_size: 80, label: "Resize terminal")
      end
    end
  end
end
