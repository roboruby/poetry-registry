# frozen_string_literal: true

module Community
  module AssistantUiElementsAgentPlan
    # A checklist for an agent's plan: a title with "n of total", a thin
    # progress bar, and one row per step marked done (check), active (spinning
    # loader, with its description) or pending (a dot). The host owns the
    # state: it passes the steps and the active index, and a Turbo morph eases
    # the bar's width to the new value.
    #
    # Adapted from @assistant-ui/elements-agent-plan (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A plan midway
    #   <%= assistant_ui_elements_agent_plan(steps: ["Read the repo", { label: "Write tests", description: "Covering the parser" }, "Open a PR"], active_index: 1) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_agent_plan

      RANGE = Community::AssistantUiElementsRangeHelper
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "steps: are Strings or { id:, label:, description: } hashes; active_index: counts the finished steps, so a value equal to the number of steps is a finished plan.",
        "The description shows only on the active step; the host changes active_index: and morphs."
      ].freeze

      option :steps, ActiveModel::Type::Value.new, default: [], doc: "Each a String or a { id:, label:, description: } hash (string or symbol keys)."
      option :active_index, :integer, default: 0, doc: "The number of finished steps; the step at this index is active."
      option :title, :string, default: "Plan", doc: "The heading and the progress bar's label."

      part "assistant-ui-elements-agent-plan", "The plan",
           states: {}
      part "assistant-ui-elements-agent-plan-step", "One step's row",
           states: { "data-state" => { condition: "the step's state", values: %w[done active pending] } }

      def step_items
        @step_items ||= Array(steps).each_with_index.map do |step, i|
          h = step.respond_to?(:to_h) && !step.is_a?(String) ? step.to_h.transform_keys(&:to_sym) : { label: step.to_s }
          { id: h[:id] || i, label: h[:label].to_s, description: h[:description].presence }
        end
      end

      def total = step_items.length
      def completed = RANGE.progress_of(active_index, total)
      def all_done? = completed >= total
      def progress = RANGE.pct(completed, total)
      def announced_progress = RANGE.announced(progress)
      def mono = SURFACES::MONO

      def state_of(index)
        return "done" if all_done? || index < completed

        index == completed ? "active" : "pending"
      end

      def status_word(state)
        { "done" => "done", "active" => "in progress", "pending" => "not started" }.fetch(state)
      end

      def step_attributes(index, item)
        state = state_of(index)
        cls = class_names("flex gap-2.5 text-[13.5px]", state == "active" && item[:description] ? "items-start" : "items-center")
        { "id" => nil, "class" => cls, "data-slot" => "assistant-ui-elements-agent-plan-step", "data-state" => state }.compact
      end

      def label_class(state)
        state == "active" ? "text-foreground/90" : "text-muted-foreground"
      end
    end
  end
end
