# frozen_string_literal: true

module Community
  module AssistantUiElementsReasoningEffort
    # A row of effort levels (Low, Medium, High) over a thin meter of the
    # thinking budget spent. With select_url: the levels are submit buttons in
    # one POST form carrying key; the controller moves the pressed level, the
    # total and the meter at once. Without it the levels are labels.
    #
    # Adapted from @assistant-ui/elements-reasoning-effort (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_reasoning_effort(levels: [{ key: "low", label: "Low", budget: 2000 }], selected_key: "low", spent: 900, select_url: "/effort") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_reasoning_effort

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "levels: are hashes {key:, label:, budget:}; selected_key: that matches none gives a budget of 0.",
        "select_url: absent renders labels (aria-current on the active one); present, one POST form with a submit button per level named key."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-reasoning-effort" do
            register
          end
        end
      end

      option :levels, ActiveModel::Type::Value.new, default: [], doc: "Effort levels {key:, label:, budget:}."
      option :selected_key, :string, default: nil, doc: "Key of the active level."
      option :spent, ActiveModel::Type::Value.new, default: 0, doc: "Thinking budget spent."
      option :select_url, :string, default: nil, doc: "POST target for choosing a level; absent renders display-only labels."
      option :id, :string, default: nil, doc: "DOM id of the root."

      part "assistant-ui-elements-reasoning-effort", "The root", states: { "data-spent" => "the spent amount" }
      part "assistant-ui-elements-reasoning-effort-header", "The title and total row"
      part "assistant-ui-elements-reasoning-effort-title", "The Thinking label"
      part "assistant-ui-elements-reasoning-effort-total", "The spent / budget text"
      part "assistant-ui-elements-reasoning-effort-levels", "The level row"
      part "assistant-ui-elements-reasoning-effort-level", "One level", states: { "data-key" => "the level key" }
      part "assistant-ui-elements-reasoning-effort-meter", "The progress track"
      part "assistant-ui-elements-reasoning-effort-meter-fill", "The progress fill"

      def items = Array(levels).map { |level| level.to_h.symbolize_keys }
      def selectable? = select_url.present?
      def selected = items.find { |level| level[:key].to_s == selected_key.to_s }
      def budget = selected ? selected[:budget] : 0
      def used = RANGE.pct(spent, budget)
      def active?(level) = level[:key].to_s == selected_key.to_s

      def fmt(number)
        whole = number.is_a?(Float) && number == number.floor ? number.to_i : number
        whole.to_s.sub(/\A(-?\d+)/) { Regexp.last_match(1).reverse.scan(/\d{1,3}/).join(",").reverse.sub(/\A,/, "") }
      end

      def width = "#{used.round(4).then { |n| n == n.floor ? n.to_i : n }}%"
      def valuenow = RANGE.announced(used)
      def valuetext = "#{fmt(spent)} of #{fmt(budget)}"

      def level_class(level)
        active = active?(level)
        class_names(
          css(:level),
          "active:scale-[0.97]": selectable?,
          "bg-background text-foreground/90": active && !selectable?,
          "text-muted-foreground": !active && !selectable?,
          css(:selectable) => selectable?
        )
      end

      private

      def field = SURFACES::FIELD
      def mono = SURFACES::MONO
      def live = SURFACES::LIVE
    end
  end
end
