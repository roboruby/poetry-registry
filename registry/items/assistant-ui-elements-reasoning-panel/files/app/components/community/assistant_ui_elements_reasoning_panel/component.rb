# frozen_string_literal: true

module Community
  module AssistantUiElementsReasoningPanel
    # A collapsible trace of reasoning steps along a timeline: a "Thinking"
    # (shimmering) label with an optional elapsed time while it streams,
    # swapping to a resting summary when it ends, and a chevron. The panel
    # lists the first visible_steps steps; the last one pulses while
    # streaming. The host re-renders the panel by its id as steps arrive.
    #
    # steps: is [{title:, body:}]. open: is the starting state; the
    # collapsible toggles in the browser.
    #
    # Adapted from assistant-ui's elements-reasoning-panel (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A streaming panel
    #   <%= assistant_ui_elements_reasoning_panel(steps: steps, visible_steps: 2, streaming: true, open: true, resting_label: "Thought for 12s", elapsed: "8s") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_reasoning_panel

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "steps: is [{title:, body:}] (symbol or string keys); visible_steps: how many show. Re-render the panel by its id as visible_steps grows.",
        "streaming: true shimmers \"Thinking\" and pulses the last visible step; false shows resting_label:.",
        "open: is the starting state only; the browser toggles it."
      ].freeze

      option :steps, ActiveModel::Type::Value.new, default: [], doc: "The reasoning steps, hashes {title:, body:}."
      option :visible_steps, :integer, default: 0, doc: "How many of the steps show."
      option :streaming, :boolean, default: false, doc: "The reasoning is still arriving."
      option :open, :boolean, default: false, doc: "The panel starts open."
      option :resting_label, :string, default: "", doc: "The label once streaming ends, e.g. \"Thought for 12s\"."
      option :elapsed, :string, doc: "Elapsed time shown beside \"Thinking\" while streaming."
      option :id, :string, doc: "The root DOM id, for a Turbo Stream to target."

      part "assistant-ui-elements-reasoning-panel", "The root", states: { "data-streaming" => "set while streaming" }
      part "assistant-ui-elements-reasoning-panel-trigger", "The disclosure button"
      part "assistant-ui-elements-reasoning-panel-label", "The swap label"
      part "assistant-ui-elements-reasoning-panel-elapsed", "The elapsed time"
      part "assistant-ui-elements-reasoning-panel-chevron", "The chevron"
      part "assistant-ui-elements-reasoning-panel-steps", "The step list"
      part "assistant-ui-elements-reasoning-panel-step", "One step", states: { "data-active" => "the step being written" }
      part "assistant-ui-elements-reasoning-panel-dot", "The step's dot"
      part "assistant-ui-elements-reasoning-panel-title", "A step's title"
      part "assistant-ui-elements-reasoning-panel-body", "A step's body"

      def root_attributes
        attrs = { class: "w-full max-w-sm" }
        attrs[:id] = id if id.present?
        attrs["data-streaming"] = "" if streaming
        super(attrs)
      end

      private

      def shown
        list = Array(steps).map { |step| step.to_h.with_indifferent_access }
        RANGE.take(list, visible_steps)
      end

      def active?(index, list) = streaming && index == list.length - 1

      def trigger_button(wiring, &)
        attrs = Poetry::Core::HTML::Attributes.merged(
          { type: "button", class: css(:trigger) }, wiring, { data: { slot: "assistant-ui-elements-reasoning-panel-trigger" } }
        )
        content_tag(:button, attrs.symbolize_keys, &)
      end

      def collapsible_options
        { open: open, content_class: "#{SURFACES::COLLAPSE_PANEL} outline-none" }
      end

      def dot_class(active)
        class_names(css(:dot), (active ? "animate-pulse bg-chart-2 motion-reduce:animate-none" : "bg-foreground/20"))
      end
    end
  end
end
