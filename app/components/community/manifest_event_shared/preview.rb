# frozen_string_literal: true

module Community
  module ManifestEventShared
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(signal: "going-fast")
      def just_added = render_component(signal: "just-added")
      def sales_end_soon = render_component(signal: "sales-end-soon")
      def canceled = render_component(signal: "canceled")
      def map_placeholder = render_component(piece: :map_placeholder, class: "h-64 rounded-xl border")
    end
  end
end
