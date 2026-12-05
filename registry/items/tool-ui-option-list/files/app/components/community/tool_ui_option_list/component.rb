# frozen_string_literal: true

module Community
  module ToolUiOptionList
    # A list of options a person picks from, one (single) or several
    # (multi, up to max_selections), with Clear and Confirm buttons. Each
    # option has a label, an optional description and lucide icon, and can
    # be disabled. Confirm swaps the list for a receipt of the chosen
    # options at once and dispatches community--tool-ui-option-list:confirm
    # with { value }; choice: renders that receipt from the server.
    #
    # Adapted from tool-ui's option-list (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Pick a deploy target
    #   <%= tool_ui_option_list(selection_mode: :single, items: [
    #         { id: "staging", label: "Staging", description: "Preview the change first" },
    #         { id: "production", label: "Production" }]) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_option_list

      MODES = %i[multi single].freeze

      AGENT_RULES = [
        "items: is a list of { id:, label:, description:, icon:, disabled: } hashes; icon: is a lucide name.",
        "Clear and Confirm only dispatch community--tool-ui-option-list:cancel and :confirm with { value }; the host page posts the choice.",
        "Render with choice: (an id, or a list of ids) to show the confirmed receipt from the server."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-option-list" do
            register
            value :mode, from: :mode_value
            value :max, from: :max_value
            value :min, from: :min_selections
            value :label, from: :confirm_label
          end
        end
        on :list do
          controller :"community--tool-ui-option-list" do
            target :list
          end
        end
        on :listbox do
          controller :"community--tool-ui-option-list" do
            action :key, on: :keydown
          end
        end
        on :option do
          controller :"community--tool-ui-option-list" do
            target :option
            action :toggle, on: :click
            action :focused, on: :focus
          end
        end
        on :clear do
          controller :"community--tool-ui-option-list" do
            target :clear
            action :clear, on: :click
          end
        end
        on :confirm do
          controller :"community--tool-ui-option-list" do
            target :confirm
            action :confirm, on: :click
          end
        end
        on :confirm_label do
          controller :"community--tool-ui-option-list" do
            target :confirm_label
          end
        end
        on :receipt do
          controller :"community--tool-ui-option-list" do
            target :receipt
          end
        end
        on :row do
          controller :"community--tool-ui-option-list" do
            target :row
          end
        end
      end

      option :items, ActiveModel::Type::Value.new, default: [], doc: "The options as a list of { id:, label:, description:, icon:, disabled: } hashes."
      option :selection_mode, :symbol, default: :multi, doc: "multi or single."
      option :min_selections, :integer, default: 1, doc: "The fewest options Confirm accepts."
      option :max_selections, :integer, doc: "The most options a multi list accepts; the rest lock once reached."
      option :default_value, ActiveModel::Type::Value.new, doc: "The id (or ids) selected on first render."
      option :choice, ActiveModel::Type::Value.new, doc: "The confirmed id (or ids): renders the receipt instead of the list."
      option :confirm_label, :string, default: "Confirm", doc: "The confirm button's text; a multi list adds the count."
      option :clear_label, :string, default: "Clear", doc: "The clear button's text."

      validates :selection_mode, inclusion: { in: MODES }

      part "tool-ui-option-list", "The root holding the list and its receipt"
      part "tool-ui-option-list-list", "The interactive list: the options and the Clear and Confirm buttons"
      part "tool-ui-option-list-option", "One option row (role=option), aria-selected when chosen"
      part "tool-ui-option-list-receipt", "The confirmed selection shown once Confirm is pressed"

      private

      def single? = selection_mode == :single
      def receipt? = choice.present?
      def mode_value = selection_mode.to_s
      def max_value = single? ? 1 : max_selections.to_i

      def rows
        @rows ||= Array(items).filter_map do |item|
          item = item.to_h.with_indifferent_access
          item if item[:id].present? && item[:label].present?
        end
      end

      def selected_ids
        @selected_ids ||= begin
          ids = Array(receipt? ? choice : default_value).map(&:to_s) & rows.map { _1[:id].to_s }
          if single? then ids.first(1)
          elsif max_selections.to_i.positive? then ids.first(max_selections.to_i)
          else ids
          end
        end
      end

      def selected?(row) = selected_ids.include?(row[:id].to_s)
      def locked? = !single? && max_selections.to_i.positive? && selected_ids.size >= max_selections.to_i
      def disabled?(row) = row[:disabled].present? || (locked? && !selected?(row))

      def active_index
        @active_index ||= rows.index { selected?(_1) && !disabled?(_1) } || rows.index { !disabled?(_1) } || 0
      end

      def option_class(index)
        class_names(css(:option), "pb-2.5" => index.zero?, "py-2.5" => index.positive? && index < rows.size - 1)
      end

      def confirm_disabled? = selected_ids.empty? || selected_ids.size < min_selections.to_i
      # The label and the count are one text, as in the original: "Confirm (2)".
      def confirm_text = !single? && selected_ids.any? ? "#{confirm_label} (#{selected_ids.size})" : confirm_label
      def receipt_shown_before?(index) = rows.first(index).any? { selected?(_1) }
    end
  end
end
