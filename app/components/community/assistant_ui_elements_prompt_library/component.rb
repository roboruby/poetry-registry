# frozen_string_literal: true

module Community
  module AssistantUiElementsPromptLibrary
    # A saved-prompt picker: a search combobox over the user's saved prompts,
    # each row showing its name and how many variables it takes, and under
    # the list a preview of the selected prompt's body with its variables as
    # chips. A prompt is {id:, name:, body:, variables: []}. The server
    # renders every prompt and hides those whose name does not contain
    # query: (case-insensitive); typing re-filters in the browser. With
    # selectable: true, the arrow keys (wrapping) and a click move the
    # selection locally and dispatch
    # community--assistant-ui-elements-prompt-library:select with {id}.
    # With insert_url:, Enter in the field (or a double-click; a single
    # click when not selectable) posts prompt_id to that route.
    #
    # Adapted from @assistant-ui/elements-prompt-library (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_prompt_library(prompts: prompts, selected_id: "summary",
    #         insert_url: composer_insert_path) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_prompt_library

      CONTROLLER = :"community--assistant-ui-elements-prompt-library"

      AGENT_RULES = [
        "prompts: is a list of hashes {id:, name:, body:, variables: []} (string keys work).",
        "query: fills the search field; the server hides rows whose name does not contain it, the browser re-filters.",
        "selectable: true moves the selection locally (arrows, click) and dispatches :select with {id}.",
        "insert_url: absent posts nothing; present, Enter, a double-click (or a click when not selectable) " \
        "POSTs prompt_id to it."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :selected_id
            value :selectable
            action :filter, on: :input
            action :keydown, on: :keydown
            action :press, on: :mousedown
            action :pick, on: :click
            action :insertRow, on: :dblclick
            action :reapply, on: :"turbo:morph-element"
          end
        end
      end

      option :prompts, ActiveModel::Type::Value.new, default: [],
                                                     doc: "The saved prompts: hashes {id:, name:, body:, variables: []}."
      option :query, :string, default: "", doc: "The search text; rows whose name does not contain it start hidden."
      option :selected_id, :string, default: "", doc: "The selected prompt's id at first render."
      option :selectable, :boolean, default: true, doc: "Arrows and clicks move the selection in the browser."
      option :insert_url, :string, default: nil, doc: "Where an inserted prompt's id posts (prompt_id); absent posts nothing."

      part "assistant-ui-elements-prompt-library", "The paper surface around the picker"
      part "assistant-ui-elements-prompt-library-search", "The search row: icon and field"
      part "assistant-ui-elements-prompt-library-input", "The combobox search field"
      part "assistant-ui-elements-prompt-library-list", "The listbox of prompts"
      part "assistant-ui-elements-prompt-library-option", "One prompt row (aria-selected when selected, hidden when filtered out)"
      part "assistant-ui-elements-prompt-library-name", "A row's prompt name"
      part "assistant-ui-elements-prompt-library-vars", "A row's variable count"
      part "assistant-ui-elements-prompt-library-empty", "The nothing-matches message"
      part "assistant-ui-elements-prompt-library-preview", "The selected prompt's preview"
      part "assistant-ui-elements-prompt-library-preview-item", "One prompt's body and chips inside the preview"
      part "assistant-ui-elements-prompt-library-variable", "A variable chip"
      part "assistant-ui-elements-prompt-library-form", "The hidden form an inserted prompt posts through"

      # The prompts with symbol keys and string values.
      # @api private
      def prompt_list
        @prompt_list ||= Array(prompts).map do |prompt|
          prompt = prompt.to_h.symbolize_keys
          { id: prompt[:id].to_s, name: prompt[:name].to_s, body: prompt[:body].to_s,
            variables: Array(prompt[:variables]).map(&:to_s) }
        end
      end

      # The listbox id; each row's id is this plus the prompt id.
      # @api private
      def list_id = @list_id ||= poetry_instance_id("assistant-ui-elements-prompt-library")

      # @api private
      def option_id(prompt) = "#{list_id}-#{prompt[:id]}"

      # Whether a prompt's name contains the query, as the original filters.
      # @api private
      def match?(prompt) = prompt[:name].downcase.include?(query.to_s.downcase)

      # @api private
      def matches = @matches ||= prompt_list.select { |prompt| match?(prompt) }

      # The selected prompt when it survives the query.
      # @api private
      def selected = @selected ||= matches.find { |prompt| prompt[:id] == selected_id.to_s }

      # Rows are buttons when something happens on them, else plain options.
      # @api private
      def interactive? = selectable || insert_url.present?

      # The search field: the original's classes and ARIA.
      # @api private
      def input_markup
        attrs = { type: "text", name: "query", value: query, placeholder: "Search prompts",
                  "aria-label": "Search saved prompts", role: "combobox",
                  "aria-expanded": matches.any?.to_s, "aria-controls": list_id, "aria-autocomplete": "list" }
        attrs[:"aria-activedescendant"] = option_id(selected) if selected
        element_tag(:input, "", **element_attributes(:input, attrs))
      end

      # One row: a button (tabindex -1 when selectable, 0 otherwise) or a div.
      # @api private
      def option_markup(prompt)
        attrs = { id: option_id(prompt), role: "option", "aria-selected": (prompt[:id] == selected_id.to_s).to_s,
                  "data-prompt-id": prompt[:id], "data-prompt-name": prompt[:name] }
        attrs[:hidden] = true unless match?(prompt)
        if interactive?
          attrs.merge!(type: "button", tabindex: selectable ? "-1" : "0", class: css(:option_interactive))
          element_tag(:button, **element_attributes(:option, attrs)) { row_content(prompt) }
        else
          element_tag(:div, **element_attributes(:option, attrs)) { row_content(prompt) }
        end
      end

      # @api private
      def row_content(prompt)
        name = element_tag(:span, prompt[:name], **element_attributes(:name))
        count = prompt[:variables].length
        return name if count.zero?

        safe_join([ name, element_tag(:span, "#{count} #{count == 1 ? 'var' : 'vars'}", **element_attributes(:vars)) ])
      end

      # The nothing-matches message, shown when no row survives the query.
      # @api private
      def empty_markup
        attrs = {}
        attrs[:hidden] = true if matches.any?
        element_tag(:span, "Nothing matches “#{query}”", **element_attributes(:empty, attrs))
      end

      # The preview: one body per prompt, the selected one shown; the box
      # itself shows only while a visible prompt is selected.
      # @api private
      def preview_markup
        attrs = {}
        attrs[:hidden] = true unless selected
        element_tag(:div, **element_attributes(:preview, attrs)) do
          safe_join(prompt_list.map { |prompt| preview_item(prompt) })
        end
      end

      # @api private
      def preview_item(prompt)
        attrs = { "data-prompt-id": prompt[:id] }
        attrs[:hidden] = true unless selected && selected[:id] == prompt[:id]
        element_tag(:div, **element_attributes(:preview_item, attrs)) do
          body = element_tag(:p, prompt[:body], class: css(:body))
          next body if prompt[:variables].empty?

          chips = element_tag(:div, class: css(:chips)) do
            safe_join(prompt[:variables].map do |variable|
              element_tag(:span, "{#{variable}}", **element_attributes(:variable))
            end)
          end
          safe_join([ body, chips ])
        end
      end
    end
  end
end
