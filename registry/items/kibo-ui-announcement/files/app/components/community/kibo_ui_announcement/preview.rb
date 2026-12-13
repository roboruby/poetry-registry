# frozen_string_literal: true

module Community
  module KiboUiAnnouncement
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |announcement|
          announcement.with_tag { "Latest update" }
          announcement.with_title { title(announcement, "New feature added", "size-4 shrink-0 text-muted-foreground") }
        end
      end

      def tagless
        render_component do |announcement|
          announcement.with_title { title(announcement, "New feature added", "size-4 shrink-0 text-muted-foreground") }
        end
      end

      def themed
        render_component(variant: :success, themed: true) do |announcement|
          announcement.with_tag { "Success" }
          announcement.with_title { title(announcement, "New feature added", "size-4 shrink-0 opacity-70") }
        end
      end

      def link
        render_component(href: "#changelog") do |announcement|
          announcement.with_tag { "Latest update" }
          announcement.with_title { title(announcement, "Read the changelog", "size-4 shrink-0 text-muted-foreground") }
        end
      end

      private

      def title(announcement, text, icon_classes)
        view = announcement.helpers
        view.safe_join([ text, view.poetry_icon(name: :"arrow-up-right", class: icon_classes) ])
      end
    end
  end
end
