# frozen_string_literal: true

module Community
  module AssistantUiElementsThreadSearch
    # A thread search: a search field over the host's threads, pinned ones
    # first under "pinned", then each group (Today, Yesterday, ...) in the
    # order its first match appears. A thread is
    # {id:, title:, group:, preview:, pinned:}. The server renders the
    # finished state for query: and active_id: (matching is a
    # case-insensitive substring of title and preview); in the browser,
    # typing filters the rows at once, ArrowUp and ArrowDown move the active
    # row with wrap-around, and the controller dispatches
    # community--assistant-ui-elements-thread-search:query-change {query}
    # and :active-change {id}. With select_url:, a click on a row or Enter
    # on an active match posts thread_id to it; without one the rows are
    # plain options and nothing posts.
    #
    # Adapted from @assistant-ui/elements-thread-search (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_thread_search(threads: threads, query: "", active_id: "t1",
    #         select_url: select_thread_path, id: "thread_search") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_thread_search

      SLOT = "assistant-ui-elements-thread-search"
      CONTROLLER = :"community--assistant-ui-elements-thread-search"
      SURFACES = Community::AssistantUiElementsSurfacesHelper
      PINNED = "pinned"

      AGENT_RULES = [
        "threads: is [{id:, title:, group:, preview:, pinned:}] (string keys work); pinned threads show first, " \
        "then each group in the order its first match appears.",
        "query: and active_id: are the starting state; the browser filters and moves the active row itself and " \
        "dispatches query-change {query} and active-change {id}.",
        "Pass select_url: and a click on a row or Enter on the active match posts thread_id to it; without it " \
        "nothing posts."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :filter, on: "input"
            action :key, on: "keydown"
            action :hold, on: "mousedown"
            action :pick, on: "click"
            action :resync, on: "turbo:morph-element"
          end
        end
        on :form do
          controller(CONTROLLER) { target :form }
        end
        on :input do
          controller(CONTROLLER) { target :input }
        end
      end

      option :threads, ActiveModel::Type::Value.new, default: [],
                                                      doc: "The threads: [{id:, title:, group:, preview:, pinned:}]."
      option :query, :string, default: "", doc: "The search text the field opens with; the list renders filtered by it."
      option :active_id, :string, doc: "The active (highlighted) thread's id."
      option :select_url, :string, doc: "Where a picked thread's id posts as thread_id; nothing posts without it."

      part SLOT, "The paper surface around the search"
      part "#{SLOT}-field", "The search field row"
      part "#{SLOT}-input", "The combobox input"
      part "#{SLOT}-list", "The listbox of groups"
      part "#{SLOT}-group", "One group of rows (data-group)"
      part "#{SLOT}-group-label", "A group's label"
      part "#{SLOT}-option", "One thread row (data-thread-id; aria-selected marks the active row)"
      part "#{SLOT}-title", "A row's title"
      part "#{SLOT}-preview", "A row's preview line"
      part "#{SLOT}-pin", "The pin icon on a pinned row"
      part "#{SLOT}-empty", "The no-match status"
      part "#{SLOT}-query", "The query echoed in the no-match status"
      part "#{SLOT}-form", "The hidden form a picked thread posts through (select_url:)"

      # The root's id (the caller's id: when given): the listbox and the
      # option ids derive from it, so they stay stable under a morph.
      def root_attributes
        super("id" => base_id)
      end

      # @api private
      def base_id = @base_id ||= poetry_instance_id(SLOT)

      # @api private
      def list_id = "#{base_id}-list"

      # @api private
      def option_id(thread) = "#{list_id}-#{thread[:id]}"

      # @api private
      def selectable? = select_url.present?

      # The threads with symbol keys and their position.
      # @api private
      def thread_list
        @thread_list ||= Array(threads).each_with_index.map do |thread, index|
          thread = thread.to_h.symbolize_keys
          { id: thread[:id].to_s, title: thread[:title].to_s, group: thread[:group].to_s,
            preview: thread[:preview].to_s, pinned: [ true, "true" ].include?(thread[:pinned]), index: index }
        end
      end

      # The original's match: title and preview, case-insensitive substring.
      # @api private
      def match?(thread) = "#{thread[:title]} #{thread[:preview]}".downcase.include?(query.to_s.downcase)

      # @api private
      def matches = thread_list.select { |thread| match?(thread) }

      # The groups as the original orders them: pinned first, then each
      # group in the order its first match appears. Groups with no match
      # render hidden after them, so the browser can bring them back.
      # @api private
      def sections
        @sections ||= begin
          pinned = thread_list.select { |thread| thread[:pinned] }
          rest = thread_list.reject { |thread| thread[:pinned] }
          groups = rest.map { |thread| thread[:group] }.uniq.map do |name|
            { name: name, label: name, rows: rest.select { |thread| thread[:group] == name } }
          end
          groups = groups.sort_by do |group|
            first = group[:rows].find { |thread| match?(thread) }
            [ first ? first[:index] : Float::INFINITY, group[:rows].first[:index] ]
          end
          pinned.any? ? [ { name: PINNED, label: PINNED, aria: "Pinned", rows: pinned, pinned: true }, *groups ] : groups
        end
      end

      # @api private
      def active_match? = matches.any? { |thread| thread[:id] == active_id.to_s }

      # @api private
      def active?(thread) = thread[:id] == active_id.to_s

      # @api private
      def input_attributes
        attrs = { "value" => query, "placeholder" => "Search threads", "aria-label" => "Search threads",
                  "role" => "combobox", "aria-expanded" => "true", "aria-controls" => list_id,
                  "aria-autocomplete" => "list", "autocomplete" => "off" }
        attrs["aria-activedescendant"] = option_id(thread_list.find { |thread| active?(thread) }) if active_match?
        element_attributes(:input, attrs)
      end

      # @api private
      def group_attributes(section)
        attrs = { "role" => "group", "aria-label" => section[:aria] || section[:label], "data-group" => section[:name],
                  "data-order" => section[:pinned] ? -1 : section[:rows].first[:index] }
        attrs["data-pinned"] = "true" if section[:pinned]
        attrs["hidden"] = true if section[:rows].none? { |thread| match?(thread) }
        element_attributes(:group, attrs)
      end

      # @api private
      def option_attributes(thread)
        attrs = { "id" => option_id(thread), "role" => "option", "aria-selected" => active?(thread).to_s,
                  "data-thread-id" => thread[:id], "data-index" => thread[:index],
                  "class" => css(selectable? ? :option_button : :option) }
        attrs.merge!("type" => "button", "tabindex" => "-1") if selectable?
        attrs["hidden"] = true unless match?(thread)
        element_attributes(:option, attrs)
      end

      # @api private
      def empty_attributes
        attrs = { "role" => "status" }
        attrs["hidden"] = true if matches.any?
        element_attributes(:empty, attrs)
      end

      # @api private
      def pin_icon
        helpers.poetry_icon(name: :pin, class: css(:pin), "aria-hidden": "true", "data-slot": "#{SLOT}-pin")
      end

      # @api private
      def search_icon
        helpers.poetry_icon(name: :search, class: css(:search_icon), "aria-hidden": "true")
      end
    end
  end
end
