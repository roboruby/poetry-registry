# frozen_string_literal: true

module Community
  module AssistantUiElementsCommandPalette
    class Preview < Poetry::Core::Preview::Base
      COMMANDS = [
        { id: "search", label: "Search threads", group: "Navigation", keys: [ "⌘", "K" ] },
        { id: "settings", label: "Open settings", group: "Navigation", keys: [ "⌘", "," ] },
        { id: "new-thread", label: "New thread", group: "Thread", keys: [ "⌘", "N" ] },
        { id: "rename", label: "Rename thread", group: "Thread", keys: [] },
        { id: "switch-model", label: "Switch model", group: "Model", keys: [ "⌘", "M" ] }
      ].freeze

      def default
        render_component(commands: COMMANDS, active_id: "settings", run_url: "/commands/run")
      end

      def empty
        render_component(commands: COMMANDS, query: "zzz")
      end
    end
  end
end
