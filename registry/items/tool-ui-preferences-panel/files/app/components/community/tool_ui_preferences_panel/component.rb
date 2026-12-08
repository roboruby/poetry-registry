# frozen_string_literal: true

module Community
  module ToolUiPreferencesPanel
    # A compact settings panel: a titled card of preference rows, each a
    # switch, a set of pill toggles or a select, grouped in optional
    # headed sections, with Cancel and Save Changes below. Save stays
    # disabled until a value differs from its default; Cancel puts every
    # control back. Each action dispatches an event carrying the values
    # for the page to save. choice: renders the receipt instead, the
    # chosen values read back with a Saved (or Error) mark.
    #
    # Adapted from tool-ui's preferences-panel (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A panel with one section
    #   <%= tool_ui_preferences_panel(title: "Notifications", sections: [
    #         { items: [{ id: "email", type: "switch", label: "Email alerts", default_checked: true }] }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_preferences_panel

      TYPES = %w[switch toggle select].freeze
      ALIGNS = %i[left center right].freeze
      DEFAULT_ACTIONS = [
        { id: "cancel", label: "Cancel", variant: :ghost },
        { id: "save", label: "Save Changes", variant: :default }
      ].freeze
      NEGATORY = %w[cancel dismiss skip no reset close decline reject back later not-now maybe-later].freeze

      AGENT_RULES = [
        "sections: is a list of { heading:, items: [...] }; an item is { id:, type: switch|toggle|select, label:, description: }.",
        "A switch takes default_checked:; a toggle takes options: [{ value:, label: }] and default_value:; " \
        "a select takes select_options: [{ value:, label: }] and default_selected:.",
        "Actions only dispatch community--tool-ui-preferences-panel:action with { id, value }; the host page saves, " \
        "and passes its promise to event.detail.waitUntil to show the button's spinner until the save settles."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-preferences-panel" do
            register(if: :interactive?)
            value :initial, from: :initial_values, if: :interactive?
            action :refresh, on: %w[poetry:switch:change poetry:toggle-group:change poetry:select:change turbo:morph-element],
                             if: :interactive?
          end
        end
        on :action do
          controller :"community--tool-ui-preferences-panel" do
            action :run, on: :click
          end
        end
        on :save do
          controller :"community--tool-ui-preferences-panel" do
            target :save
            action :run, on: :click
          end
        end
      end

      option :title, :string, doc: "The heading over the panel."
      option :sections, ActiveModel::Type::Value.new, default: [],
                                                     doc: "A list of { heading:, items: } hashes; see the agent rules for an item."
      option :actions, ActiveModel::Type::Value.new,
             doc: "A list of { id:, label:, variant:, disabled:, loading: } hashes; default Cancel and Save Changes."
      option :align, :symbol, default: :right, doc: "left, center or right: where the actions sit."
      option :choice, ActiveModel::Type::Value.new,
             doc: "A hash of item id to the saved value: renders the read-only receipt."
      option :error, ActiveModel::Type::Value.new, doc: "With choice:, a hash of item id to an error message."

      validates :align, inclusion: { in: ALIGNS }

      part "tool-ui-preferences-panel", "The article holding the card and its actions (or the receipt)"
      part "tool-ui-preferences-panel-row", "One preference: its label and description beside its control or saved value"
      part "tool-ui-preferences-panel-actions", "The action buttons under the card"

      private

      def receipt? = !choice.nil?
      def interactive? = !receipt?
      def errors = (error || {}).to_h.transform_keys(&:to_s).reject { |_, message| message.blank? }
      def errors? = receipt? && errors.any?

      def instance_id = @instance_id ||= poetry_instance_id("tool-ui-preferences-panel")
      def control_id(item) = "#{instance_id}-#{item[:id]}"

      def section_list
        Array(sections).filter_map do |section|
          section = section.to_h.with_indifferent_access
          items = Array(section[:items]).map { |item| item.to_h.with_indifferent_access }
                                        .select { |item| item[:id].present? && TYPES.include?(item[:type].to_s) }
          { heading: section[:heading].presence, items: items } if items.any?
        end
      end

      def choices
        @choices ||= (choice || {}).to_h.transform_keys(&:to_s)
      end

      def choices_of(item) = item[:type].to_s == "toggle" ? Array(item[:options]) : Array(item[:select_options])

      def option_list(item)
        choices_of(item).map { |opt| opt.to_h.with_indifferent_access }
      end

      def initial_value(item)
        case item[:type].to_s
        when "switch" then item[:default_checked] == true
        when "toggle" then (item[:default_value].presence || option_list(item).first&.dig(:value)).to_s
        else (item[:default_selected].presence || option_list(item).first&.dig(:value)).to_s
        end
      end

      def initial_values
        section_list.flat_map { _1[:items] }.to_h { |item| [ item[:id].to_s, initial_value(item) ] }
      end

      def value_of(item)
        choices.key?(item[:id].to_s) ? choices[item[:id].to_s] : initial_value(item)
      end

      def display_value(item)
        value = value_of(item)
        return value == true || value.to_s == "true" ? "On" : "Off" if item[:type].to_s == "switch"

        option_list(item).find { |opt| opt[:value].to_s == value.to_s }&.dig(:label) || value.to_s
      end

      def stack?(item) = item[:type].to_s != "switch" && !receipt?

      def action_list
        list = Array(actions).map { |action| action.to_h.with_indifferent_access }.select { _1[:id].present? }
        list = DEFAULT_ACTIONS.map(&:with_indifferent_access) if list.empty?
        list.map do |action|
          variant = action[:variant].presence&.to_sym || (NEGATORY.include?(action[:id].to_s) ? :ghost : :default)
          action.merge(variant: variant, label: action[:label].presence || action[:id].to_s.humanize)
        end
      end
    end
  end
end
