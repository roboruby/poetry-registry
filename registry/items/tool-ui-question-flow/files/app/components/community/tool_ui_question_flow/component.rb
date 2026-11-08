# frozen_string_literal: true

module Community
  module ToolUiQuestionFlow
    # A guided question card for an assistant's tool call, in three modes.
    # Upfront (steps:) holds every step and walks them in the browser with
    # Back and Next, a segmented progress bar and a slide between steps,
    # then dispatches community--tool-ui-question-flow:complete with
    # { answers } (step id to option ids). Progressive (step:, title:,
    # items:) shows one step the host branches from: Next dispatches :select
    # with { value } (the chosen ids) and Back (back: true) dispatches :back.
    # Receipt (choice:) shows the summary of a finished flow.
    #
    # Adapted from tool-ui's question-flow (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Two upfront steps
    #   <%= tool_ui_question_flow(steps: [
    #         { id: "stack", title: "Pick a stack", items: [{ id: "rails", label: "Rails" }, { id: "hanami", label: "Hanami" }] },
    #         { id: "extras", title: "Extras", selection_mode: :multi, items: [{ id: "auth", label: "Auth" }] }]) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_question_flow

      MODES = %i[single multi].freeze

      AGENT_RULES = [
        "Upfront: steps: is a list of { id:, title:, description:, selection_mode:, items: [{ id:, label:, description:, disabled: }] }.",
        "Progressive: step:, title:, description:, items:, selection_mode:, default_value:, back:; Next dispatches :select with { value }.",
        "Receipt: choice: { title:, summary: [{ label:, value: }] } renders the finished summary from the server.",
        "The component only dispatches community--tool-ui-question-flow:select, :back, :step-change and :complete; the host page posts them."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-question-flow" do
            register
            value :total, from: :total_steps
          end
        end
        on :step_label do
          controller(:"community--tool-ui-question-flow") { target :label }
        end
        on :progress do
          controller(:"community--tool-ui-question-flow") { target :progress }
        end
        on :segment_fill do
          controller(:"community--tool-ui-question-flow") { target :segment }
        end
        on :step do
          controller(:"community--tool-ui-question-flow") { target :step }
        end
        on :listbox do
          controller(:"community--tool-ui-question-flow") { action :key, on: :keydown }
        end
        on :option do
          controller :"community--tool-ui-question-flow" do
            target :option
            action :toggle, on: :click
            action :focused, on: :focus
          end
        end
        on :back do
          controller :"community--tool-ui-question-flow" do
            target :back
            action :back, on: :click
          end
        end
        on :next do
          controller :"community--tool-ui-question-flow" do
            target :next
            action :next, on: :click
          end
        end
        on :next_label do
          controller(:"community--tool-ui-question-flow") { target :nextLabel }
        end
      end

      option :steps, ActiveModel::Type::Value.new, doc: "Upfront mode: a list of { id:, title:, description:, selection_mode:, items: } steps walked in the browser."
      option :step, :integer, default: 1, doc: "Progressive mode: this step's number (from 1)."
      option :title, :string, doc: "Progressive mode: the question."
      option :description, :string, doc: "Progressive mode: a line under the question."
      option :items, ActiveModel::Type::Value.new, default: [], doc: "Progressive mode: the options as { id:, label:, description:, disabled: } hashes."
      option :selection_mode, :symbol, default: :single, doc: "Progressive mode: single or multi."
      option :default_value, ActiveModel::Type::Value.new, doc: "Progressive mode: the ids selected on first render."
      option :back, :boolean, default: false, doc: "Progressive mode: show Back (from step 2), which dispatches :back."
      option :choice, ActiveModel::Type::Value.new, doc: "Receipt mode: { title:, summary: [{ label:, value: }] }."

      validates :selection_mode, inclusion: { in: MODES }

      part "tool-ui-question-flow", "The root (role=form, or role=status as a receipt)"
      part "tool-ui-question-flow-step", "One step's body: its question and listbox; data-enter and data-exit ride it while it slides"
      part "tool-ui-question-flow-option", "One option row (role=option), aria-selected when chosen"
      part "tool-ui-question-flow-receipt", "The summary card of a finished flow"

      private

      def receipt? = choice.present?
      def upfront? = !receipt? && steps.present?
      def total_steps = upfront? ? flow_steps.size : 0
      def first_step = upfront? ? 1 : [ step.to_i, 1 ].max
      def show_back? = !upfront? && back && first_step > 1
      def next_text = upfront? && flow_steps.size == 1 ? "Complete" : "Next"
      def step_text = upfront? ? "Step 1 of #{flow_steps.size}" : "Step #{first_step}"

      def receipt
        @receipt ||= begin
          data = choice.to_h.with_indifferent_access
          summary = Array(data[:summary]).map { _1.to_h.with_indifferent_access }.select { _1[:label].present? }
          { title: data[:title].to_s, summary: summary }
        end
      end

      def flow_steps
        @flow_steps ||= if upfront?
          Array(steps).filter_map do |raw|
            raw = raw.to_h.with_indifferent_access
            next if raw[:id].blank? || raw[:title].blank?

            build_step(raw[:id], raw[:title], raw[:description], raw[:items] || raw[:options], raw[:selection_mode], [])
          end
        else
          [ build_step("current", title, description, items, selection_mode, default_value) ]
        end
      end

      def build_step(id, title, description, raw_items, mode, selected)
        mode = mode.to_s == "multi" ? :multi : :single
        rows = Array(raw_items).filter_map do |item|
          item = item.to_h.with_indifferent_access
          item if item[:id].present? && item[:label].present?
        end
        ids = Array(selected).map(&:to_s) & rows.map { _1[:id].to_s }
        ids = ids.first(1) if mode == :single
        active = rows.index { ids.include?(_1[:id].to_s) && _1[:disabled].blank? } || rows.index { _1[:disabled].blank? } || 0
        { id: id.to_s, title: title.to_s, description: description.presence, mode: mode, rows: rows, selected: ids, active: active,
          dom_id: "#{instance_id}-#{id.to_s.parameterize}" }
      end

      def instance_id = @instance_id ||= poetry_instance_id("tool-ui-question-flow")
      def first_selected? = flow_steps.first[:selected].any?

      def option_class(index, size)
        class_names(css(:option), "pb-2.5" => index.zero?, "py-2.5" => index.positive? && index < size - 1)
      end
    end
  end
end
