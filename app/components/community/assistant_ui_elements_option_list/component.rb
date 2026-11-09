# frozen_string_literal: true

module Community
  module AssistantUiElementsOptionList
    # A list of options the agent asks the person to choose from, in one of
    # three renderings. With choice: (the committed answer) it is a receipt of
    # just the chosen options, focusable, taking no input. With confirm_url:
    # it is open: in single mode each option is a submit button that commits
    # on pick; in multiple mode each is a checkbox, capped at max_selections,
    # with a count and a confirm button enabled from min_selections. Without
    # either it only displays its options.
    #
    # The open list is one form posting ids[] to confirm_url. The host
    # answers with a Turbo Stream that replaces the list (give it an id:)
    # with the receipt (choice:), or with the open list and error: when the
    # answer was rejected. The controller keeps the multiple selection in the
    # browser, shows pending at once on submit, and moves focus to the
    # receipt when the swap took it away.
    #
    # Adapted from @assistant-ui/elements-option-list (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui;
    # its receipt focus from @assistant-ui/elements-receipt-focus, ported
    # inline as this item's controller.
    #
    # @example A single question
    #   <%= assistant_ui_elements_option_list(id: "options_#{question.id}", options: question.options,
    #         confirm_url: answer_question_path(question)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_option_list

      MODES = %w[single multiple].freeze

      AGENT_RULES = [
        "options: is [{id:, label:, description:, disabled:}]; ids are compared as strings.",
        "choice: (an array of ids) renders the receipt; confirm_url: renders the open list; neither renders a plain list.",
        "The open list posts ids[] to confirm_url; answer with a Turbo Stream replacing the list by its id: " \
        "with choice: on success or error: on a rejected answer."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-option-list" do
            register
            value :mode, from: :selection_mode
            value :min, from: :min_count
            value :max, from: :max_count
            action :morphed, on: "turbo:morph-element"
            action :ended, on: "turbo:submit-end"
          end
        end
      end

      option :options, ActiveModel::Type::Value.new, default: [], doc: "Rows of [{id:, label:, description:, disabled:}]."
      option :selection_mode, :string, default: "single", doc: "single (picking commits) or multiple (checkboxes and a confirm)."
      option :default_value, ActiveModel::Type::Value.new, default: [], doc: "Ids selected at the start."
      option :min_selections, ActiveModel::Type::Value.new, default: 1, doc: "The fewest options a multiple selection confirms with."
      option :max_selections, ActiveModel::Type::Value.new, doc: "The most options a multiple selection may hold (default: all)."
      option :confirm_url, :string, doc: "Where the answer posts as ids[]; without it the list only displays."
      option :confirm_label, :string, default: "Confirm"
      option :choice, ActiveModel::Type::Value.new, doc: "The committed answer (ids); renders the receipt."
      option :error, :string, doc: "Why the last answer was rejected, shown under the options."

      validates :selection_mode, inclusion: { in: MODES }

      part "assistant-ui-elements-option-list", "The list",
           states: { "data-state" => { condition: "receipt, open or pending (display has none)", values: %w[receipt open pending] } }
      part "assistant-ui-elements-option-list-option", "One option (data-option-id, data-selected)"
      part "assistant-ui-elements-option-list-checkbox", "A multiple option's checkbox square"
      part "assistant-ui-elements-option-list-spinner", "The pending spinner"
      part "assistant-ui-elements-option-list-label", "An option's label"
      part "assistant-ui-elements-option-list-description", "An option's description"
      part "assistant-ui-elements-option-list-count", "The multiple selection's count"
      part "assistant-ui-elements-option-list-confirm", "The confirm button"
      part "assistant-ui-elements-option-list-error", "The rejected answer's message (role alert)"
      part "assistant-ui-elements-option-list-empty", "The receipt's Nothing selected"

      def root_attributes
        attrs = if receipt?
                  { "data-state" => "receipt", "tabindex" => "-1" }
        elsif open?
                  { "role" => "group", "data-state" => "open" }
        else
                  {}
        end
        super(attrs)
      end

      private

      def receipt? = !choice.nil?

      def open? = !receipt? && confirm_url.present?

      def multiple? = selection_mode == "multiple"

      def rows = Array(options).map { _1.to_h.with_indifferent_access }

      def ids = rows.map { _1[:id].to_s }

      def chosen
        picked = Array(choice).map(&:to_s)
        rows.select { picked.include?(_1[:id].to_s) }
      end

      # The starting selection, the original's defaultValue filtered to known ids.
      def selected_ids = @selected_ids ||= Array(default_value).map(&:to_s).select { ids.include?(_1) }

      def selected?(row) = selected_ids.include?(row[:id].to_s)

      def count = selected_ids.length

      def max_count
        n = rows.length
        Community::AssistantUiElementsRangeHelper.clamp(max_selections.nil? ? n : max_selections, 0, n).floor
      end

      def min_count = Community::AssistantUiElementsRangeHelper.clamp(min_selections, 0, max_count).floor

      def can_confirm? = count >= min_count && count <= max_count

      def unavailable?(row) = row[:disabled] == true || (multiple? && !selected?(row) && count >= max_count)

      def icon_tag(name, element, **attrs)
        render(Poetry::Ui::Icon::Component.new(name: name, class: css(element), "aria-hidden": "true", **attrs))
      end

      def option_data(row, state = {})
        { "data-slot" => "assistant-ui-elements-option-list-option", "data-option-id" => row[:id].to_s }.merge(state)
      end

      # The open list's button for one option: a submit carrying its id in
      # single mode, a checkbox toggled in the browser in multiple mode.
      def option_button(row, &)
        unavailable = unavailable?(row)
        attrs = option_data(row, "data-selected" => selected?(row).to_s, "data-unavailable" => unavailable.to_s)
        attrs["aria-disabled"] = "true" if unavailable
        attrs["disabled"] = true if row[:disabled] == true
        attrs["class"] = css(:option)
        if multiple?
          attrs.merge!("type" => "button", "role" => "checkbox", "aria-checked" => selected?(row).to_s,
                       "data-action" => "community--assistant-ui-elements-option-list#toggle")
          element_tag(:button, **attrs, &)
        else
          button_tag(type: :submit, name: "ids[]", value: row[:id].to_s, **attrs, &)
        end
      end

      # The label and the optional description, as the original's OptionText.
      def option_text(row)
        content_tag(:span, class: css(:text)) do
          safe_join([
            content_tag(:span, row[:label], class: css(:label), "data-slot": "assistant-ui-elements-option-list-label"),
            (content_tag(:span, row[:description], class: css(:description), "data-slot": "assistant-ui-elements-option-list-description") if row[:description].present?)
          ].compact)
        end
      end

      def confirm_attributes
        attrs = { "data-slot" => "assistant-ui-elements-option-list-confirm", "class" => css(:confirm) }
        attrs["aria-disabled"] = "true" unless can_confirm?
        attrs
      end
    end
  end
end
