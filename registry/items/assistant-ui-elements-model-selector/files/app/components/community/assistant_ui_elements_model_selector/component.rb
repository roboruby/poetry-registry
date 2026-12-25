# frozen_string_literal: true

module Community
  module AssistantUiElementsModelSelector
    # A model picker for a chat composer: a trigger showing the chosen
    # model (its mark, its name and the reasoning effort), opening a
    # popover with the model list (an optional search box over it, a check
    # on the chosen one, a description under each name) and, for a model
    # that reasons, a Thinking row of effort levels. The choice lands in
    # hidden inputs (name: and effort_name:) the host's composer form
    # submits; with url: a change submits its own small form there. The
    # effort is sticky: switching to a model without efforts and back
    # keeps the level picked before.
    #
    # Adapted from assistant-ui's elements-model-selector and
    # elements-model-selection (MIT, Copyright (c) 2026 AgentbaseAI Inc.),
    # https://github.com/assistant-ui/assistant-ui.
    #
    # @example A composer's model picker
    #   <%= assistant_ui_elements_model_selector(models: [
    #         { id: "opus", name: "Claude Opus", description: "Most capable", efforts: true },
    #         { id: "haiku", name: "Claude Haiku", description: "Fastest" }
    #       ], value: "opus", effort: "medium", variant: :ghost, size: :sm) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_model_selector

      IDENTIFIER = "community--assistant-ui-elements-model-selector"
      DEFAULT_EFFORT_OPTIONS = [
        { id: "low", name: "Low" }, { id: "medium", name: "Med" }, { id: "high", name: "High" }
      ].freeze
      VARIANTS = %i[outline ghost muted].freeze
      SIZES = %i[default sm lg].freeze
      ALIGNS = %i[start center end].freeze
      EFFORT_LABEL = "Thinking"

      AGENT_RULES = [
        "models: is a list of hashes {id:, name:, description:, icon:, disabled:, keywords:, efforts:} " \
        "(string keys work); efforts: true means Low/Med/High, or pass a list of {id:, name:}.",
        "icon: is a lucide name or html-safe markup such as assistant_ui_logos(provider: :claude, class: \"size-4\").",
        "Render it inside the composer form: the hidden inputs name: (\"model\") and effort_name: (\"effort\") carry " \
        "the choice. Pass url: instead to post every change to that route on its own."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :value, from: :selected_id
            value :effort, from: :effort_value
            value :efforts, from: :efforts_map
            action :select, on: "poetry:command:select"
          end
        end
      end

      option :models, ActiveModel::Type::Value.new, default: [], doc: "The models offered: hashes {id:, name:, description:, icon:, disabled:, keywords:, efforts:}."
      option :value, :string, doc: "The chosen model's id; the first model when absent."
      option :effort, :string, doc: "The chosen effort id (low, medium, high or a custom one); kept across models."
      option :searchable, :boolean, default: false, doc: "Shows a search box over the model list."
      option :variant, :symbol, default: :outline, doc: "The trigger's look: outline, ghost or muted."
      option :size, :symbol, default: :default, doc: "The trigger's size: default, sm or lg."
      option :align, :symbol, default: :start, doc: "The panel's alignment to the trigger: start, center or end."
      option :name, :string, default: "model", doc: "The hidden model input's name."
      option :effort_name, :string, default: "effort", doc: "The hidden effort input's name."
      option :url, :string, doc: "When given, every change submits a form with both inputs to this URL."
      option :open, :boolean, default: false, doc: "Server-renders the panel open."

      validates :variant, inclusion: { in: VARIANTS }
      validates :size, inclusion: { in: SIZES }
      validates :align, inclusion: { in: ALIGNS }

      part "assistant-ui-elements-model-selector", "The root around the hidden inputs and the popover"
      part "assistant-ui-elements-model-selector-trigger", "The combobox button (it wears the popover's popover-trigger slot) | states: data-variant, data-size"
      part "assistant-ui-elements-model-selector-value", "The chosen model's mark, name and effort in the trigger"
      part "assistant-ui-elements-model-selector-effort-radio", "One effort level | states: data-state=checked|unchecked"
      part "assistant-ui-elements-model-selector-effort", "The Thinking row of effort radios, hidden for a model without efforts"

      # The models with indifferent keys.
      # @api private
      def model_list
        @model_list ||= Array(models).map { |model| model.to_h.with_indifferent_access }
      end

      # The chosen model's id.
      # @api private
      def selected_id
        (value.presence || model_list.first&.dig(:id)).to_s
      end

      # The chosen model, if the id names one.
      # @api private
      def selected_model
        model_list.find { |model| model[:id].to_s == selected_id }
      end

      # A model's effort levels: [] when it has none (getModelEfforts).
      # @api private
      def efforts_for(model)
        levels = model&.dig(:efforts)
        return [] if levels.blank?
        return DEFAULT_EFFORT_OPTIONS if levels == true

        Array(levels).map do |level|
          level = level.to_h.with_indifferent_access
          { id: level[:id].to_s, name: level[:name].to_s }
        end
      end

      # The chosen model's effort levels.
      # @api private
      def efforts = @efforts ||= efforts_for(selected_model)

      # The effort that applies to the chosen model, or nil (resolveEffort).
      # @api private
      def active_effort
        effort.to_s if efforts.any? { |level| level[:id] == effort.to_s }
      end

      # The effort as given, sticky across models (the controller resolves it).
      # @api private
      def effort_value = effort.to_s

      # Every model's effort levels by id, for the controller.
      # @api private
      def efforts_map
        model_list.to_h { |model| [ model[:id].to_s, efforts_for(model) ] }
      end

      # The name of the active effort, for the trigger.
      # @api private
      def active_effort_name
        efforts.find { |level| level[:id] == active_effort }&.dig(:name)
      end

      # The trigger's accessible name.
      # @api private
      def trigger_label
        return "Select model" unless selected_model

        [ "Model: #{selected_model[:name]}", active_effort_name ].compact.join(" ")
      end

      # The trigger's classes: the base and its variant and size.
      # @api private
      def trigger_class
        [ css(:trigger), css(:"trigger_#{variant}"), css(:"trigger_size_#{size}") ].join(" ")
      end

      # The trigger button: the popover wiring (its id, slot, toggle action and
      # aria-controls) with the original's combobox role and listbox popup.
      # @api private
      def trigger_attributes(wiring)
        Poetry::Core::HTML::Attributes.merged(
          { "type" => "button", "class" => trigger_class, "role" => "combobox", "aria-label" => trigger_label,
            "data-variant" => variant.to_s, "data-size" => size.to_s, "data-model-selector-trigger" => "" },
          wiring.to_h.stringify_keys
        ).merge("aria-haspopup" => "listbox").symbolize_keys
      end

      # One list row's options. The search reads the name and the id as one
      # text, so a run of letters inside either finds the model, and the
      # model's own keywords from their start. Both go in as data
      # attributes (Command's keywords: and filter_value: options leaked
      # out as raw attributes before Poetry 0.2.0), and disabled: only when
      # the model is.
      # @api private
      def item_options(model)
        options = { class: css(:item), "data-model-selector-item": "", "data-name": model[:name].to_s,
                    "data-keywords": Array(model[:keywords]).join(" ").presence,
                    "data-filter-value": "#{model[:name]} #{model[:id]}" }
        options[:"data-checked"] = "" if model[:id].to_s == selected_id
        options[:disabled] = true if model[:disabled].present?
        options
      end

      # A model's mark: html-safe markup as given, a name through poetry_icon.
      # @api private
      def icon_markup(icon)
        return if icon.blank?
        return icon if icon.respond_to?(:html_safe?) && icon.html_safe?

        render(Poetry::Ui::Icon::Component.new(name: icon.to_s.to_sym))
      end

      # The search box's own and the unfiltered list's classes.
      # @api private
      def command_class
        searchable ? css(:command) : "#{css(:command)} #{css(:command_unfiltered)}"
      end

      # The two hidden inputs.
      # @api private
      def hidden_inputs
        safe_join([
          hidden_field_tag(name, selected_id, id: nil, "data-model-selector-input": "model"),
          hidden_field_tag(effort_name, active_effort.to_s, id: nil, "data-model-selector-input": "effort")
        ])
      end
    end
  end
end
