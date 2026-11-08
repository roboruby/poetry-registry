# frozen_string_literal: true

module Community
  module CultUiExpandableScreen
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Get started") do |screen|
          screen.with_trigger { "Get started" }
          tag.div("Everything you need to launch, in one place.", class: "p-10 pt-20")
        end
      end

      def card_panel
        render_component(label: "Release notes", content_class: "border bg-card text-card-foreground", content_radius: "16px") do |screen|
          screen.with_trigger(variant: :outline) { "Read the release notes" }
          tag.div("Faster builds, a new editor and twelve fixes.", class: "p-10 pt-20")
        end
      end

      def expanded
        render_component(label: "Welcome", default_expanded: true) do |screen|
          screen.with_trigger { "Open" }
          tag.div("Rendered open by the server.", class: "p-10 pt-20")
        end
      end
    end
  end
end
