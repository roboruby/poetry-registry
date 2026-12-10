# frozen_string_literal: true

module Community
  module CultUiAiInstructions
    # A manager for the instructions an assistant follows: a ghost trigger
    # with a count of the active ones, opening a searchable list above it
    # where each instruction toggles on and off (a checked square, an
    # accent row) and, when it has full text, previews that text in a hover
    # card beside the row. A footer row opens a dialog that adds a custom
    # instruction to the list. The server renders the given instructions
    # and the active ids; the controller toggles, counts, keeps hidden
    # inputs (name:) current and dispatches change and create events.
    #
    # Adapted from cult-ui's ai-instructions (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # is a compound of parts with value and instructions callbacks; this
    # one is one component whose callbacks are events.
    #
    # @example Instructions for a chat composer, one active
    #   <%= cult_ui_ai_instructions(instructions: [
    #         { id: "concise", title: "Be Concise", description: "Keep responses short",
    #           content: "Provide brief, focused responses." },
    #         { id: "typescript", title: "Prefer TypeScript", description: "Use TypeScript over JavaScript" }
    #       ], value: %w[concise], name: "instructions") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_ai_instructions

      IDENTIFIER = "community--cult-ui-ai-instructions"
      # The item the controller clones for an instruction made in the dialog.
      PROTOTYPE = { id: "prototype", title: "", description: "", content: " ", custom: true }.freeze

      AGENT_RULES = [
        "instructions: is a list of hashes {id:, title:, description:, content:, custom:} (string keys work); " \
        "content: is the full text the hover preview shows, and a row without it has no preview.",
        "value: lists the active ids. Listen for community--cult-ui-ai-instructions:change (detail.value, the ids) " \
        "and :create (detail.instruction); or pass name: and hidden inputs name[] carry the ids in a host form.",
        "Instructions made in the dialog live in the page only: persist them from the create event."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :value, from: :active_ids
            value :name, from: :input_name
            action :select, on: "poetry:command:select"
            action :highlight, on: "poetry:command:highlight"
            action :opened, on: "poetry:popover:open"
            action :closed, on: "poetry:popover:closed"
          end
        end
      end

      option :instructions, ActiveModel::Type::Value.new, default: [],
                                                          doc: "The instructions: hashes {id:, title:, description:, content:, custom:}."
      option :value, ActiveModel::Type::Value.new, default: [], doc: "The ids of the active instructions."
      option :label, :string, default: "Instructions", doc: "The trigger's label."
      option :heading, :string, default: "Available Instructions", doc: "The list's heading."
      option :placeholder, :string, default: "Search instructions...", doc: "The search box's placeholder."
      option :empty_text, :string, default: "No instructions found.", doc: "What the list says when nothing matches."
      option :create_label, :string, default: "New Instruction", doc: "The footer row that opens the dialog."
      option :dialog_title, :string, default: "Create Instruction", doc: "The dialog's title."
      option :dialog_description, :string, default: "Create a custom instruction to guide the AI's behavior.",
                                           doc: "The dialog's description."
      option :name, :string, doc: "When given, hidden inputs name[] carry the active ids in a host form."

      part "cult-ui-ai-instructions", "The root around the trigger, the popover, the dialog and the hidden inputs"
      part "cult-ui-ai-instructions-count", "The trigger's count of active instructions, hidden at zero"
      part "cult-ui-ai-instructions-checkbox", "The row's square, filled and checked while active"
      part "cult-ui-ai-instructions-footer", "The row under the list that opens the dialog"
      part "cult-ui-ai-instructions-form", "The dialog's form"

      # The instructions with indifferent keys and string ids.
      # @api private
      def instruction_list
        @instruction_list ||= Array(instructions).map do |instruction|
          instruction = instruction.to_h.with_indifferent_access
          { id: instruction[:id].to_s, title: instruction[:title].to_s, description: instruction[:description].to_s,
            content: instruction[:content].to_s.presence,
            custom: [ instruction[:custom], instruction[:is_custom], instruction[:isCustom] ].any?(true) }
        end
      end

      # The active ids, as given and once each.
      # @api private
      def active_ids = @active_ids ||= Array(value).map(&:to_s).uniq

      # The hidden inputs' name, or "" for none.
      # @api private
      def input_name = name.to_s

      # Whether an instruction is active.
      # @api private
      def active?(instruction) = active_ids.include?(instruction[:id])

      # The base for the ids the component asks for.
      # @api private
      def base_id = @base_id ||= poetry_instance_id("cult-ui-ai-instructions")

      # The dialog's form id, for the Create button outside it.
      # @api private
      def form_id = "#{base_id}-form"

      # A row's attributes: its state, its check and its preview's text as its description.
      # @api private
      def item_attributes(instruction, index)
        on = active?(instruction)
        attributes = { class: css(:item), "data-cult-ui-ai-instructions-item": "", "data-state": on ? "active" : "inactive",
                       "data-checked": on.to_s, "aria-checked": on.to_s }
        attributes[:"aria-describedby"] = preview_text_id(index) if instruction[:content]
        attributes
      end

      # The id of a row's preview text.
      # @api private
      def preview_text_id(index) = "#{base_id}-preview-#{index}"

      # A row's square, title and description, and its preview when it has full text.
      # @api private
      def instruction_body(instruction, index)
        safe_join([
          content_tag(:span, render(Poetry::Ui::Icon::Component.new(name: :"square-check", class: css(:check))),
                      class: css(:checkbox), "aria-hidden": "true", "data-slot": "cult-ui-ai-instructions-checkbox"),
          content_tag(:span, class: css(:text)) do
            safe_join([
              content_tag(:span, instruction[:title], class: css(:title), "data-cult-ui-ai-instructions-title": ""),
              content_tag(:span, instruction[:description], class: css(:description),
                                                            "data-cult-ui-ai-instructions-description": "")
            ])
          end,
          (preview(instruction, index) if instruction[:content])
        ].compact)
      end

      # The hover card over a row: its trigger is a span over the whole row.
      # @api private
      def preview(instruction, index)
        card = Poetry::Ui::HoverCard::Component.new(side: :right, align: :start, side_offset: 8, open_delay: 300,
                                                    close_delay: 100, class: css(:preview_root),
                                                    content_class: css(:preview),
                                                    "data-cult-ui-ai-instructions-preview": "")
        render(card) do |hover|
          hover.with_trigger(compose: true) { |wiring| content_tag(:span, "", class: css(:preview_trigger), **wiring) }
          preview_body(instruction, index)
        end
      end

      # What the hover card shows.
      # @api private
      def preview_body(instruction, index)
        content_tag(:div, class: css(:preview_body)) do
          safe_join([
            content_tag(:div, class: css(:preview_head)) do
              safe_join([
                content_tag(:span, instruction[:title], class: css(:preview_title), "data-cult-ui-ai-instructions-title": ""),
                content_tag(:span, instruction[:description], class: css(:preview_description),
                                                              "data-cult-ui-ai-instructions-description": "")
              ])
            end,
            content_tag(:div, content_tag(:p, instruction[:content], id: preview_text_id(index), class: css(:preview_text),
                                                                     "data-cult-ui-ai-instructions-content": ""),
                        class: css(:preview_box)),
            (content_tag(:span, "Custom instruction", class: css(:custom)) if instruction[:custom])
          ].compact)
        end
      end

      # The hidden inputs: a blank one so an empty choice still submits, then one per active id.
      # @api private
      def hidden_inputs
        return if input_name.blank?

        safe_join([
          hidden_field_tag("#{input_name}[]", "", id: nil, "data-cult-ui-ai-instructions-blank": ""),
          *active_ids.map { |id| hidden_field_tag("#{input_name}[]", id, id: nil, "data-cult-ui-ai-instructions-input": "") }
        ])
      end
    end
  end
end
