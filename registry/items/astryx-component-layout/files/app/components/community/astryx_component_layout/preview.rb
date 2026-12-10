# frozen_string_literal: true

module Community
  module AstryxComponentLayout
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(padding: 4, class: "h-64") do |layout|
          view = layout.helpers
          layout.with_header { region(view, "Page title", "border-b font-semibold") }
          layout.with_footer { region(view, "Footer: status bar or actions", "border-t text-xs text-muted-foreground") }
          region(view, "Main content area. This is the scrollable center section of the layout.", "h-full overflow-auto text-muted-foreground")
        end
      end

      def with_panels
        render_component(padding: 4, class: "h-64") do |layout|
          view = layout.helpers
          layout.with_start { region(view, "Start", "w-32 shrink-0 border-e") }
          layout.with_end { region(view, "End", "w-32 shrink-0 border-s") }
          region(view, "Content", "h-full overflow-auto")
        end
      end

      def content_width
        render_component(padding: 4, content_width: 360) do |layout|
          region(layout.helpers, "Held to 360px and centred in the row.", "text-muted-foreground")
        end
      end

      private

      # Plain markup standing in for a region, padded with the layout's inset.
      def region(view, text, classes)
        view.tag.div(text, class: "px-(--astryx-layout-padding-own-outer-x) py-(--astryx-layout-padding-own-outer-y) text-sm #{classes}")
      end
    end
  end
end
