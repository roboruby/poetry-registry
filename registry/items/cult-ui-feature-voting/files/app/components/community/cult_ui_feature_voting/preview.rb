# frozen_string_literal: true

module Community
  module CultUiFeatureVoting
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |list|
          list.with_item(value: "dark-mode", title: "Dark Mode", description: "System-wide dark mode", votes: 142, voted: true)
          list.with_item(value: "api", title: "API Access", description: "Public API for integrations", votes: 203)
          list.with_item(value: "export", title: "Export to PDF", description: "Reports as PDF files", votes: 67)
        end
      end

      def inline
        render_component(layout: :inline, sort: :none) do |list|
          list.with_item(value: "dark-mode", title: "Dark mode", description: "System-aware dark theme")
          list.with_item(value: "hotkeys", title: "Keyboard shortcuts", description: "Customizable hotkeys", votes: 3)
        end
      end

      def compact
        render_component(layout: :compact, sort: :none) do |list|
          list.with_item(value: "inline-editing", title: "Inline editing", votes: 12)
          list.with_item(value: "batch", title: "Batch operations", votes: 8)
        end
      end

      def disabled
        render_component(disabled: true) do |list|
          list.with_item(value: "dark-mode", title: "Dark Mode", votes: 12)
        end
      end
    end
  end
end
