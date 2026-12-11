# frozen_string_literal: true

module Community
  module CultUiMockBrowserWindow
    class Preview < Poetry::Core::Preview::Base
      ITEMS = [
        { label: "Overview", active: true, icon: :house },
        { label: "Users", badge: "12", icon: :users },
        { label: "Analytics", badge: "new", icon: :"chart-line" },
        { label: "Settings", icon: :settings }
      ].freeze

      def default
        render_component(class: "w-full")
      end

      def chrome_dashboard
        render_component(variant: :chrome, header_style: :full, size: :lg, show_sidebar: true,
                         url: "https://example.com/dashboard", sidebar_items: ITEMS, class: "w-full")
      end

      def safari_right_sidebar
        render_component(variant: :safari, header_style: :full, show_sidebar: true, sidebar_position: :right,
                         class: "w-full") { "Content" }
      end

      def top_bar
        render_component(header_style: :full, size: :sm, show_sidebar: true, sidebar_position: :top,
                         sidebar_items: ITEMS.first(3), class: "w-full")
      end
    end
  end
end
