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
      ALIGNS = %i[left center right].freeze
      VARIANTS = %i[default secondary outline ghost destructive link].freeze
      NEGATORY = %w[cancel dismiss skip no reset close decline reject back later not-now maybe-later].freeze

      AGENT_RULES = [
        "items: is a list of { id:, label:, description:, icon:, disabled: } hashes; icon: is a lucide name.",
        "Clear and Confirm only dispatch community--tool-ui-option-list:cancel and :confirm with { value }; the host page posts the choice.",
        "Render with choice: (an id, or a list of ids) to show the confirmed receipt from the server.",
        "actions: replaces Clear and Confirm with { id:, label:, variant:, confirm_label:, shortcut:, icon:, disabled:, loading: } " \
        "hashes; id cancel clears and id confirm confirms, any other id only dispatches :action with { id, value }."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-option-list" do
            register
            value :mode, from: :mode_value
            value :max, from: :max_value
            value :min, from: :min_selections
            value :label, from: :confirm_text_base
            value :confirm_timeout, from: :confirm_timeout
            action :escape, on: :keydown, at: :window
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
        on :button do
          controller :"community--tool-ui-option-list" do
            target :button
            action :run, on: :click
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
      option :actions, ActiveModel::Type::Value.new,
             doc: "The buttons in place of Clear and Confirm: { id:, label:, variant:, confirm_label:, shortcut:, icon:, disabled:, loading: } " \
                  "hashes. id cancel clears and id confirm confirms; a confirm_label: asks for a second press."
      option :align, :symbol, default: :right, doc: "Where the buttons sit from the sm container width up: left, center or right."
      option :confirm_timeout, :integer, default: 3000,
                                         doc: "How long, in milliseconds, a button with confirm_label: waits for its second press."

      validates :selection_mode, inclusion: { in: MODES }
      validates :align, inclusion: { in: ALIGNS }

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

      # The buttons: the host's, or Clear and Confirm. As in the original a
      # button with no variant is ghost when its id says no and default
      # otherwise.
      def buttons
        @buttons ||= begin
          list = Array(actions).map { |entry| entry.to_h.with_indifferent_access }.select { _1[:id].present? }
          list = [ { id: "cancel", label: clear_label, variant: :ghost }, { id: "confirm", label: confirm_label } ]
                 .map(&:with_indifferent_access) if list.empty?
          list.map do |entry|
            variant = entry[:variant].presence&.to_sym
            variant = NEGATORY.include?(entry[:id].to_s) ? :ghost : :default unless VARIANTS.include?(variant)
            entry.merge(variant: variant, label: entry[:label].presence || entry[:id].to_s.humanize)
          end
        end
      end

      def confirm_text_base = buttons.find { _1[:id].to_s == "confirm" }&.dig(:label) || confirm_label

      # The label and the count are one text, as in the original: "Confirm (2)".
      def confirm_text = !single? && selected_ids.any? ? "#{confirm_text_base} (#{selected_ids.size})" : confirm_text_base

      def button_text(button) = button[:id].to_s == "confirm" ? confirm_text : button[:label].to_s

      # A button's attributes: its id and labels for the controller's
      # two-step confirm, the shortcut in its name as the original writes
      # it, the host's disabled (data-locked) beside the selection's, and
      # loading.
      def button_attributes(button)
        text = button_text(button)
        locked = button[:disabled].present?
        disabled = locked || (button[:id].to_s == "cancel" && selected_ids.empty?) ||
                   (button[:id].to_s == "confirm" && confirm_disabled?)
        attributes = {
          variant: button[:variant], class: css(:button), disabled: disabled,
          label: (button[:shortcut].present? ? "#{text} (#{button[:shortcut]})" : nil),
          "data-action-id": button[:id], "data-label": button[:label].to_s, "data-confirm-label": button[:confirm_label].presence,
          "data-shortcut": button[:shortcut].presence, "data-locked": (locked ? "" : nil),
          "data-loading": (button[:loading].present? ? "" : nil), "aria-busy": (button[:loading].present? ? "true" : nil)
        }
        attributes.compact.merge(stimulus_attributes_for(:button))
      end
      def receipt_shown_before?(index) = rows.first(index).any? { selected?(_1) }
    end
  end
end
