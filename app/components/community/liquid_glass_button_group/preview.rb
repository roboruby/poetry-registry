# frozen_string_literal: true

module Community
  module LiquidGlassButtonGroup
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Message") do |group|
          safe_join([ group.item { "Archive" }, group.item { "Report" }, group.separator,
                      group.item(icon: :ellipsis, label: "More") ])
        end
      end

      def together_and_apart
        render_component(label: "Message") do |bar|
          safe_join([
                      bar.group(class: "bg-primary text-primary-foreground") { |back| back.item(icon: :"arrow-left", reveal: "Back") },
                      bar.group { |actions| safe_join([ actions.item(icon: :archive) { "Archive" }, actions.item(icon: :flag) { "Report" } ]) }
                    ])
        end
      end

      def clear = render_component(label: "Later", material: :clear) { |group| group.item(icon: :clock, reveal: "Snooze") }

      def split
        render_component(size: :lg, label: "Follow", class: "bg-info text-background") do |group|
          safe_join([ group.item { "Follow" }, group.separator, group.item(icon: :"chevron-down", label: "Follow options") ])
        end
      end

      def text
        render_component(size: :lg, label: "Branch", class: "bg-primary text-primary-foreground") do |group|
          safe_join([ group.text(icon: :"git-branch") { "main" }, group.separator, group.item(icon: :copy) { "Copy" } ])
        end
      end

      def small = render_component(size: :sm, label: "Edit") { |group| safe_join(%w[Cut Copy Paste].map { |word| group.item { word } }) }

      def vertical
        render_component(label: "Map", orientation: :vertical, size: :lg) do |group|
          safe_join([ group.item(icon: :plus, label: "Zoom in", class: "px-0"),
                      group.item(icon: :minus, label: "Zoom out", class: "px-0"), group.separator,
                      group.item(icon: :"locate-fixed", label: "My location", class: "px-0") ])
        end
      end

      def disabled = render_component(label: "Edit", disabled: true) { |group| safe_join(%w[Cut Copy].map { |word| group.item { word } }) }

      def quick = render_component(label: "Save", tempo: :quick) { |group| group.item { "Save" } }
    end
  end
end
