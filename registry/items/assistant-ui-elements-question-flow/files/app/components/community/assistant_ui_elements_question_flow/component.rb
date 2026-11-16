# frozen_string_literal: true

module Community
  module AssistantUiElementsQuestionFlow
    # A short run of questions the agent asks one after another, each an
    # option list, in one of three renderings. With choice: (the committed
    # answers, {step_id => [option ids]}) it is a receipt: each answered
    # question with its chosen labels, focusable, taking no input. With
    # complete_url: it is open: one step at a time with a counter, a
    # progress bar and Back; Next keeps the step's answer in the browser and
    # the last step posts every answer at once to complete_url as
    # answers[<step_id>][]. With neither it displays every question and its
    # options.
    #
    # Each step's options are the merged assistant-ui-elements-option-list,
    # composed. The host answers the final post with a Turbo Stream that
    # replaces the flow by its id: with choice: on success, or with error:
    # and default_value: when the answers were rejected (the flow reopens on
    # its last step with the answers kept). The controller steps through the
    # questions and moves focus to the receipt when the swap took it away.
    #
    # Adapted from @assistant-ui/elements-question-flow (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui;
    # its receipt focus from @assistant-ui/elements-receipt-focus, ported
    # inline as this item's controller.
    #
    # @example A setup interview
    #   <%= assistant_ui_elements_question_flow(id: "flow_#{flow.id}", steps: flow.steps,
    #         complete_url: flow_answers_path(flow), complete_label: "Start") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_question_flow

      AGENT_RULES = [
        "steps: is [{id:, question:, description:, options: [{id:, label:, description:, disabled:}], " \
        "selection_mode:, min_selections:, max_selections:}]; ids are compared as strings.",
        "choice: ({step_id => [ids]}) renders the receipt; complete_url: renders the open flow; neither displays every step.",
        "The last step posts answers[<step_id>][] for every step to complete_url (the last list's own ids[] rides along); " \
        "answer with a Turbo Stream replacing the flow by its id: with choice: on success or error: and default_value: on a rejection."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-question-flow" do
            register
            action :morphed, on: "turbo:morph-element"
            action :ended, on: "turbo:submit-end"
          end
        end
      end

      option :steps, ActiveModel::Type::Value.new, default: [], doc: "The questions, in order."
      option :default_value, ActiveModel::Type::Value.new, default: {}, doc: "Answers selected at the start, {step_id => [ids]}."
      option :complete_url, :string, doc: "Where the last step posts answers[<step_id>][]; without it the flow only displays."
      option :complete_label, :string, default: "Submit", doc: "The last step's confirm label (the others read Next)."
      option :choice, ActiveModel::Type::Value.new, doc: "The committed answers, {step_id => [ids]}; renders the receipt."
      option :error, :string, doc: "Why the answers were rejected; reopens the flow on its last step with the message."

      part "assistant-ui-elements-question-flow", "The flow",
           states: { "data-state" => { condition: "receipt or open", values: %w[receipt open] } }
      part "assistant-ui-elements-question-flow-step", "One step's question and options (data-step-id)"
      part "assistant-ui-elements-question-flow-toolbar", "The open flow's counter and Back row"
      part "assistant-ui-elements-question-flow-counter", "n of total"
      part "assistant-ui-elements-question-flow-back", "Back to the previous step"
      part "assistant-ui-elements-question-flow-progress", "The progress bar (role progressbar)"
      part "assistant-ui-elements-question-flow-progress-fill", "The progress bar's fill"
      part "assistant-ui-elements-question-flow-header", "A step's question and description"
      part "assistant-ui-elements-question-flow-question", "A step's question"
      part "assistant-ui-elements-question-flow-description", "A step's description"
      part "assistant-ui-elements-question-flow-answer", "One answered question in the receipt"
      part "assistant-ui-elements-question-flow-answer-question", "The receipt row's question"
      part "assistant-ui-elements-question-flow-answer-labels", "The receipt row's chosen labels"

      def root_attributes
        attrs = if receipt?
                  { "data-state" => "receipt", "tabindex" => "-1" }
        elsif open?
                  { "data-state" => "open" }
        else
                  { "data-state" => "open", "data-display" => "true" }
        end
        super(attrs)
      end

      private

      def receipt? = !choice.nil?

      def open? = !receipt? && complete_url.present?

      def rows = @rows ||= Array(steps).map { _1.to_h.with_indifferent_access }

      def total = rows.length

      def answers_for(source, row) = Array(source.to_h.with_indifferent_access[row[:id].to_s]).map(&:to_s)

      def options_of(row) = Array(row[:options]).map { _1.to_h.with_indifferent_access }

      # Receipt rows: each step with a non-empty answer, its labels in options order.
      def answered
        rows.filter_map do |row|
          picked = answers_for(choice, row)
          next if picked.empty?

          labels = options_of(row).select { picked.include?(_1[:id].to_s) }.map { _1[:label] }
          [ row, labels.join(", ") ]
        end
      end

      # The step the server shows: the first, or the last after a rejection.
      def current = @current ||= error.present? ? [ total - 1, 0 ].max : 0

      def last?(index) = index == total - 1

      def prefix = @prefix ||= poetry_instance_id("question-flow")

      def question_id(row) = "#{prefix}-#{row[:id]}"

      def width(index)
        value = ((index + 1).to_f / total) * 100
        value == value.floor ? value.to_i : value
      end

      def step_attributes(row, element, **extra)
        { "data-slot" => "assistant-ui-elements-question-flow-step", "data-step-id" => row[:id].to_s, "class" => css(element) }.merge(extra)
      end

      def question_header(row, element)
        content_tag(:div, class: css(element), "data-slot": "assistant-ui-elements-question-flow-header") do
          safe_join([
            content_tag(:p, row[:question], id: question_id(row), class: css(:question),
                                            "data-slot": "assistant-ui-elements-question-flow-question"),
            (if row[:description].present?
               content_tag(:p, row[:description], class: css(:description),
                                                  "data-slot": "assistant-ui-elements-question-flow-description")
             end)
          ].compact)
        end
      end

      def display_list(row)
        render(Community::AssistantUiElementsOptionList::Component.new(
                 options: options_of(row), class: css(:list), "aria-labelledby": question_id(row)
               ))
      end

      # The step's open option list: Next on every step but the last, the
      # last carrying complete_label and the rejection's error.
      def open_list(row, index)
        settings = {
          options: options_of(row), selection_mode: row[:selection_mode].presence || "single",
          default_value: answers_for(default_value, row), confirm_url: complete_url,
          confirm_label: last?(index) ? complete_label : "Next", class: css(:list), "aria-labelledby": question_id(row)
        }
        settings[:min_selections] = row[:min_selections] unless row[:min_selections].nil?
        settings[:max_selections] = row[:max_selections] unless row[:max_selections].nil?
        settings[:error] = error if last?(index) && error.present?
        render(Community::AssistantUiElementsOptionList::Component.new(**settings))
      end

      def progress_attributes
        n = current + 1
        { "data-slot" => "assistant-ui-elements-question-flow-progress", "role" => "progressbar",
          "aria-label" => "Question progress", "aria-valuenow" => n, "aria-valuemin" => 1, "aria-valuemax" => total,
          "aria-valuetext" => "Question #{n} of #{total}", "class" => css(:progress) }
      end

      def back_button
        attrs = { type: "button", class: css(:back), "data-slot": "assistant-ui-elements-question-flow-back",
                  data: { action: "community--assistant-ui-elements-question-flow#back" } }
        attrs[:hidden] = true if current.zero?
        button_tag("Back", **attrs)
      end
    end
  end
end
