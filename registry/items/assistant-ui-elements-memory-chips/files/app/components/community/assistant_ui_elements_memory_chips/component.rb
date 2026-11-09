# frozen_string_literal: true

module Community
  module AssistantUiElementsMemoryChips
    # A small header ("remembered 2" or "memory") over a wrapping row of
    # rounded chips. Added and updated chips are blue, existing ones sit on
    # the field surface, and each chip fades and scales in. With a forget_url
    # each chip carries an x button that submits a DELETE with its memory_id.
    #
    # Adapted from @assistant-ui/elements-memory-chips (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_memory_chips(chips: [{ id: "m1", text: "Vegetarian", change: "added" }], forget_url: "/memories") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_memory_chips

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "chips: are hashes {id:, text:, change:}; change is the string added, updated or existing.",
        "The header counts chips whose change is not existing; with none it reads memory.",
        "forget_url: is optional; without it no forget button renders. Each button submits a DELETE with a hidden memory_id.",
        "Each chip's DOM id is memory_<id>."
      ].freeze

      option :chips, ActiveModel::Type::Value.new, default: [], doc: "Memories {id:, text:, change:}, in order."
      option :forget_url, :string, default: nil, doc: "URL each chip's forget button deletes to; absent means no button."

      part "assistant-ui-elements-memory-chips", "The root"
      part "assistant-ui-elements-memory-chips-header", "The icon and count row"
      part "assistant-ui-elements-memory-chips-count", "The count text"
      part "assistant-ui-elements-memory-chips-list", "The chip row"
      part "assistant-ui-elements-memory-chips-chip", "One memory",
           states: { "data-change" => { condition: "the memory's change", values: %w[added updated existing] } }
      part "assistant-ui-elements-memory-chips-forget", "A chip's forget button"

      def rows
        Array(chips).map { |chip| chip.to_h.symbolize_keys.merge(change: chip.to_h.symbolize_keys[:change].to_s) }
      end

      def fresh = rows.count { |chip| chip[:change] != "existing" }

      def count_label = fresh.positive? ? "remembered #{fresh}" : "memory"

      def chip_class(chip)
        base = "group flex items-center gap-1 rounded-full py-1 pr-1 pl-2.5 text-xs"
        tone = chip[:change] == "existing" ? "#{SURFACES::FIELD} text-muted-foreground" : "bg-chart-2/12 text-chart-2"
        "#{base} #{tone}"
      end

      def forget_class = "#{SURFACES::GHOST_BUTTON} size-4"

      def count_class = "#{SURFACES::MONO} text-muted-foreground"
    end
  end
end
