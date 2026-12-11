# frozen_string_literal: true

module Community
  module CultUiPromptLibrary
    # A library of prompt templates: a ghost trigger opening a searchable
    # list above it, the prompts in groups by category, each previewed in a
    # hover card beside its row. Choosing a row copies its prompt to the
    # clipboard, marks the row as the last one chosen, closes the list and
    # dispatches an event. A footer row opens a dialog that adds a prompt to
    # a Custom group. The server renders the given prompts; the controller
    # copies, marks, adds rows and dispatches the events.
    #
    # Adapted from cult-ui's prompt-library (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # is a compound of parts with select and prompts callbacks; this one is
    # one component whose callbacks are events.
    #
    # @example A library with two prompts
    #   <%= cult_ui_prompt_library(prompts: [
    #         { id: "code-review", title: "Code Review", description: "Review code for best practices",
    #           prompt: "Please review the following code.", category: "Development" },
    #         { id: "write-tests", title: "Write Tests", description: "Generate unit tests",
    #           prompt: "Please write unit tests for this code.", category: "Testing" }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_prompt_library

      IDENTIFIER = "community--cult-ui-prompt-library"
      # The row the controller clones for a prompt made in the dialog.
      PROTOTYPE = { index: "prototype", id: "prototype", title: "", description: "", prompt: " ", category: "{category}", custom: true }.freeze

      AGENT_RULES = [
        "prompts: is a list of hashes {id:, title:, description:, prompt:, category:, custom:} (string keys work); " \
        "rows sit in groups by category in the order first given, and custom: true rows sit in the Custom group.",
        "Choosing a row copies its prompt (copy: false turns that off) and dispatches " \
        "community--cult-ui-prompt-library:select with detail {id, title, prompt, category}; " \
        "a prompt made in the dialog dispatches :create with detail.prompt and lives in the page only: persist it from that event."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :copy, from: :copy
            action :select, on: "poetry:command:select"
            action :highlight, on: "poetry:command:highlight"
            action :opened, on: "poetry:popover:open"
            action :closed, on: "poetry:popover:closed"
          end
        end
      end

      option :prompts, ActiveModel::Type::Value.new, default: [],
                                                     doc: "The prompts: hashes {id:, title:, description:, prompt:, category:, custom:}."
      option :copy, :boolean, default: true, doc: "Whether choosing a row copies its prompt to the clipboard."
      option :label, :string, default: -> { I18n.t("community.cult_ui_prompt_library.label", default: "Prompts") },
                              doc: "The trigger's label."
      option :search_placeholder, :string,
             default: -> { I18n.t("community.cult_ui_prompt_library.search_placeholder", default: "Search prompts...") },
             doc: "The search box's placeholder."
      option :empty_text, :string,
             default: -> { I18n.t("community.cult_ui_prompt_library.empty", default: "No prompts found.") },
             doc: "What the list says when nothing matches."
      option :create_label, :string,
             default: -> { I18n.t("community.cult_ui_prompt_library.create", default: "New Prompt") },
             doc: "The footer row that opens the dialog."
      option :dialog_title, :string,
             default: -> { I18n.t("community.cult_ui_prompt_library.dialog_title", default: "Create Prompt") },
             doc: "The dialog's title."
      option :dialog_description, :string,
             default: lambda {
               I18n.t("community.cult_ui_prompt_library.dialog_description",
                      default: "Create a custom prompt template for quick access.")
             },
             doc: "The dialog's description."

      part "cult-ui-prompt-library", "The root around the trigger, the popover and the dialog"
      part "cult-ui-prompt-library-footer", "The row under the list that opens the dialog"
      part "cult-ui-prompt-library-form", "The dialog's form"

      # The prompts with indifferent keys and string ids.
      # @api private
      def prompt_list
        @prompt_list ||= Array(prompts).each_with_index.map do |entry, index|
          entry = entry.to_h.with_indifferent_access
          { index: index, id: entry[:id].to_s, title: entry[:title].to_s, description: entry[:description].to_s,
            prompt: entry[:prompt].to_s.presence, category: entry[:category].to_s.presence,
            custom: [ entry[:custom], entry[:is_custom], entry[:isCustom] ].any?(true) }
        end
      end

      # The category groups, in the order each category first appears.
      # @api private
      def category_groups
        prompt_list.reject { |entry| entry[:custom] }.group_by { |entry| entry[:category] || label }.to_a
      end

      # The prompts made custom, for the Custom group.
      # @api private
      def custom_prompts = prompt_list.select { |entry| entry[:custom] }

      # The Custom group's heading.
      # @api private
      def custom_heading = t("community.cult_ui_prompt_library.custom", default: "Custom")

      # The base for the ids the component asks for.
      # @api private
      def base_id = @base_id ||= poetry_instance_id("cult-ui-prompt-library")

      # The dialog's form id, for the Create button outside it.
      # @api private
      def form_id = "#{base_id}-form"

      # A row's attributes: its last-chosen state and its category for the event.
      # @api private
      def item_attributes(entry)
        attributes = { class: css(:item), "data-cult-ui-prompt-library-item": "", "data-state": "idle" }
        attributes[:"data-category"] = entry[:category] if entry[:category]
        attributes[:"aria-describedby"] = preview_text_id(entry[:index]) if entry[:prompt]
        attributes
      end

      # The id of a row's preview text.
      # @api private
      def preview_text_id(index) = "#{base_id}-preview-#{index}"

      # A row's title and description, and its preview when it has a prompt.
      # @api private
      def prompt_body(entry)
        safe_join([
          content_tag(:span, class: css(:text)) do
            safe_join([
              content_tag(:span, entry[:title], class: css(:title), "data-cult-ui-prompt-library-title": ""),
              content_tag(:span, entry[:description], class: css(:description), "data-cult-ui-prompt-library-description": "")
            ])
          end,
          (preview(entry) if entry[:prompt])
        ].compact)
      end

      # The hover card over a row: its trigger is a span over the whole row.
      # @api private
      def preview(entry)
        card = Poetry::Ui::HoverCard::Component.new(side: :right, align: :start, side_offset: 8, open_delay: 300,
                                                    close_delay: 100, class: css(:preview_root),
                                                    content_class: css(:preview),
                                                    "data-cult-ui-prompt-library-preview": "")
        render(card) do |hover|
          hover.with_trigger(compose: true) { |wiring| content_tag(:span, "", class: css(:preview_trigger), **wiring) }
          preview_body(entry)
        end
      end

      # What the hover card shows.
      # @api private
      def preview_body(entry)
        content_tag(:div, class: css(:preview_body)) do
          safe_join([
            content_tag(:div, class: css(:preview_head)) do
              safe_join([
                content_tag(:span, entry[:title], class: css(:preview_title), "data-cult-ui-prompt-library-title": ""),
                content_tag(:span, entry[:description], class: css(:preview_description),
                                                        "data-cult-ui-prompt-library-description": "")
              ])
            end,
            content_tag(:div, content_tag(:p, entry[:prompt], id: preview_text_id(entry[:index]), class: css(:preview_text),
                                                             "data-cult-ui-prompt-library-content": ""),
                        class: css(:preview_box)),
            (content_tag(:span, category_line(entry[:category]), class: css(:meta), "data-cult-ui-prompt-library-category": "") if entry[:category]),
            (content_tag(:span, custom_line, class: css(:meta), "data-cult-ui-prompt-library-custom": "") if entry[:custom])
          ].compact)
        end
      end

      # The hover card's category line.
      # @api private
      def category_line(category) = t("community.cult_ui_prompt_library.category", category: category, default: "Category: %{category}")

      # The hover card's line for a prompt made in the dialog.
      # @api private
      def custom_line = t("community.cult_ui_prompt_library.custom_prompt", default: "Custom prompt")
    end
  end
end
