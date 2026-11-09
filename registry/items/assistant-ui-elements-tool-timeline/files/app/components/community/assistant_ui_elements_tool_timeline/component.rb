# frozen_string_literal: true

module Community
  module AssistantUiElementsToolTimeline
    # A collapsible timeline of the tools an assistant used: a shimmering
    # label while it works that swaps to a resting summary, a chevron, and the
    # steps (icon, verb, chip) with optional per-file add/remove stats. The
    # last visible step shimmers while streaming. The host re-renders the
    # timeline by its id as visible_steps grows.
    #
    # steps: is [{id:, verb:, chip:, icon:}] (icon a lucide name); stats: is
    # [{file:, added:, removed:}]. open: is the starting state; the
    # collapsible toggles in the browser.
    #
    # Adapted from assistant-ui's elements-tool-timeline (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A streaming timeline
    #   <%= assistant_ui_elements_tool_timeline(steps: steps, visible_steps: 3, streaming: true, open: true, active_label: "Working", resting_label: "Worked for 18s") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_tool_timeline

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "steps: is [{id:, verb:, chip:, icon:}] with icon a lucide name; visible_steps: how many show. Re-render by its id as visible_steps grows.",
        "streaming: true shimmers active_label and the last visible step; false shows resting_label:.",
        "stats: is [{file:, added:, removed:}]; open: is the starting state only."
      ].freeze

      option :steps, ActiveModel::Type::Value.new, default: [], doc: "The steps, hashes {id:, verb:, chip:, icon:}."
      option :visible_steps, :integer, default: 0, doc: "How many of the steps show."
      option :streaming, :boolean, default: false, doc: "The assistant is still working."
      option :open, :boolean, default: false, doc: "The timeline starts open."
      option :resting_label, :string, default: "", doc: "The label once streaming ends, e.g. \"Worked for 18s\"."
      option :active_label, :string, default: "", doc: "The shimmering label while streaming, e.g. \"Working\"."
      option :stats, ActiveModel::Type::Value.new, default: [], doc: "File stats, hashes {file:, added:, removed:}."
      option :id, :string, doc: "The root DOM id, for a Turbo Stream to target."

      part "assistant-ui-elements-tool-timeline", "The root", states: { "data-streaming" => "true while streaming" }
      part "assistant-ui-elements-tool-timeline-trigger", "The disclosure button"
      part "assistant-ui-elements-tool-timeline-chevron", "The chevron"
      part "assistant-ui-elements-tool-timeline-label", "The swap label"
      part "assistant-ui-elements-tool-timeline-steps", "The step list"
      part "assistant-ui-elements-tool-timeline-step", "One step", states: { "data-active" => "the step being run" }
      part "assistant-ui-elements-tool-timeline-step-icon", "A step's icon"
      part "assistant-ui-elements-tool-timeline-chip", "A step's chip"
      part "assistant-ui-elements-tool-timeline-stats", "The stats row"
      part "assistant-ui-elements-tool-timeline-stat", "One file's stat"
      part "assistant-ui-elements-tool-timeline-added", "Added lines"
      part "assistant-ui-elements-tool-timeline-removed", "Removed lines"

      def root_attributes
        attrs = { class: "w-full max-w-sm" }
        attrs[:id] = id if id.present?
        attrs["data-streaming"] = streaming ? "true" : "false"
        super(attrs)
      end

      private

      def shown
        list = Array(steps).map { |step| step.to_h.with_indifferent_access }
        RANGE.take(list, visible_steps)
      end

      def stat_list = Array(stats).map { |stat| stat.to_h.with_indifferent_access }

      def active?(index, list) = streaming && index == list.length - 1

      def trigger_button(wiring, &)
        attrs = Poetry::Core::HTML::Attributes.merged(
          { type: "button", class: css(:trigger) }, wiring, { data: { slot: "assistant-ui-elements-tool-timeline-trigger" } }
        )
        content_tag(:button, attrs.symbolize_keys, &)
      end

      def collapsible_options
        { open: open, content_class: "#{SURFACES::COLLAPSE_PANEL} outline-none" }
      end
    end
  end
end
