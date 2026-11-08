# frozen_string_literal: true

module Community
  module AssistantUiComposerTriggerPopover
    class Preview < Poetry::Core::Preview::Base
      CATEGORIES = [
        { id: "writing", label: "Writing", items: [
          { id: "summarize", type: "command", label: "Summarize", description: "Condense the thread", icon: "list" },
          { id: "translate", type: "command", label: "Translate", description: "Into another language", icon: "languages" }
        ] },
        { id: "code", label: "Code", items: [
          { id: "explain", type: "command", label: "Explain", description: "Walk through a snippet", icon: "message-circle" }
        ] }
      ].freeze

      def default
        render_component(for: "preview-composer", categories: CATEGORIES, open: true,
          icon_map: { "writing" => "pen-line", "code" => "code", "list" => "list", "languages" => "languages", "message-circle" => "message-circle" })
      end
    end
  end
end
