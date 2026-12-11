# frozen_string_literal: true

module Community
  module AstryxComponentChatToolCalls
    # The tool calls an agent made in one reply, one row each: a status
    # icon, the tool's name in monospace, the node that ran it as a neutral
    # badge, the target it acted on, green additions and red deletions, and
    # the duration of a finished call. No calls render nothing, one renders
    # its row inline, and several collapse into a header that shows the
    # latest call and the count while closed, and a wrench with "N tool
    # calls" while open, over the list of every call.
    #
    # A pending or running call shows a spinner, a complete one a check in
    # a circle, a failed one a cross in a circle with its message as the
    # icon's title. The status is read out from visually hidden text. A
    # call with result detail is a disclosure: its row is a button that
    # shows and hides the detail under it. The group and each such row are
    # Poetry collapsibles, so the open state, aria-expanded and the list's
    # height animation are the collapsible's own.
    #
    # Adapted from Astryx's ChatToolCalls (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Chat/ChatToolCalls.tsx at v0.7.22. The original's
    # defaultIsExpanded is expanded:, and its call items are hashes with
    # snake_case keys.
    #
    # @example A single call, and a group that starts open
    #   <%= astryx_component_chat_tool_calls(calls: [{ name: "bash", target: "git status", duration: "1.2s" }]) %>
    #   <%= astryx_component_chat_tool_calls(expanded: true, calls: [
    #         { name: "read", target: "src/app.rb", duration: "30ms" },
    #         { name: "edit", target: "src/app.rb", duration: "85ms", additions: 24, deletions: 8 }
    #       ]) %>
    # @example A failed call, and a call whose output opens under its row
    #   <%= astryx_component_chat_tool_calls(calls: [
    #         { name: "bash", target: "yarn lint", status: :error, error_message: "3 lint errors found" },
    #         { name: "bash", target: "yarn test", node: "cli:remote-server", duration: "1.8s",
    #           result_detail: poetry_code_block(code: output, language: "bash", size: :sm) }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_chat_tool_calls

      STATUSES = %i[pending running complete error].freeze
      KEYS = %i[name status target duration node additions deletions stats error_message result_detail].freeze
      # The glyphs of a finished call; a pending or running one shows the spinner.
      ICONS = { complete: :"circle-check", error: :"circle-x" }.freeze
      # A letter of a right-to-left script: text with none is set left to
      # right, so its start survives the ellipsis on either page.
      RTL_LETTER = /[\p{Adlam}\p{Arabic}\p{Hebrew}\p{Mandaic}\p{Nko}\p{Samaritan}\p{Syriac}\p{Thaana}]/

      Call = Struct.new(*KEYS, keyword_init: true)

      AGENT_RULES = [
        "calls: is an array of hashes, one per tool call: name:, status: (pending, running, complete - the " \
        "default - or error), target:, duration: (shown once complete), node:, additions:, deletions:, stats:, " \
        "error_message: and result_detail:.",
        "One call renders inline; several collapse into a header with the latest call and the count. " \
        "expanded: true starts the group open; label: replaces \"N tool calls\" in the open header.",
        "result_detail: (a poetry_code_block of the diff or the output) makes the call's row a disclosure " \
        "that shows it.",
        "Always pass status: for a call still running or failed: without it a call reads as complete."
      ].freeze

      option :calls, ActiveModel::Type::Value.new, required: true,
                                                   doc: "The tool calls, an array of hashes: name:, status:, " \
                                                        "target:, duration:, node:, additions:, deletions:, " \
                                                        "stats:, error_message:, result_detail:."
      option :label, :string, doc: "The open group's header in place of \"N tool calls\"."
      option :expanded, :boolean, default: false, doc: "Starts a group of several calls open."

      part "astryx-component-chat-tool-calls", "The column holding one call's row, or a group of several"
      part "astryx-component-chat-tool-calls-group", "Several calls: a collapsible holding the header and the list",
           states: { "data-open" => "the list is open", "data-closed" => "the list is closed" }
      part "astryx-component-chat-tool-calls-list", "The rows of a group, inside the collapsible's panel"
      part "astryx-component-chat-tool-calls-call", "A call with result detail: a collapsible holding its row " \
                                                    "and its detail",
           states: { "data-open" => "the detail is shown", "data-closed" => "the detail is hidden" }
      part "astryx-component-chat-tool-calls-row", "One call's row (a call with detail has its button instead)"
      part "astryx-component-chat-tool-calls-status", "The status icon or spinner, with the status read out",
           states: { "data-status" => { condition: "always", values: STATUSES.map(&:to_s) } }
      part "astryx-component-chat-tool-calls-name", "The tool's name, in monospace, cut with an ellipsis"
      part "astryx-component-chat-tool-calls-node-label", "The node badge's label"
      part "astryx-component-chat-tool-calls-target", "What the call acted on, cut with an ellipsis"
      part "astryx-component-chat-tool-calls-stats", "The additions, the deletions and the free stats"
      part "astryx-component-chat-tool-calls-additions", "The count added, in the success colour"
      part "astryx-component-chat-tool-calls-deletions", "The count removed, in the error colour"
      part "astryx-component-chat-tool-calls-duration", "How long a complete call took"
      part "astryx-component-chat-tool-calls-group-icon", "The open header's wrench"
      part "astryx-component-chat-tool-calls-label", "The open header's words: \"N tool calls\" or label:"
      part "astryx-component-chat-tool-calls-count", "The closed header's wrench and count"
      part "astryx-component-chat-tool-calls-count-number", "The number of calls"
      part "astryx-component-chat-tool-calls-chevron", "The chevron at the end of the header, or of a row with " \
                                                       "detail; it turns a half turn while open"

      # Reads the calls, refusing what is not an array of tool calls.
      # @api private
      def before_render
        entries
      end

      # Nothing renders for no calls.
      # @api private
      def render? = entries.any?

      # The column: a group of several calls, or the one call inline.
      # @api private
      def call
        element_tag(:div, entries.many? ? group : call_markup(entries.first), **root_attributes)
      end

      private

      # The calls as structs, each with its status as a symbol.
      def entries
        @entries ||= begin
          unless calls.is_a?(Array)
            raise ArgumentError, "astryx_component_chat_tool_calls calls: must be an array of tool calls, " \
                                 "for example calls: [{ name: \"search\", status: :complete }]"
          end

          calls.map { |entry| read(entry) }
        end
      end

      def read(entry)
        given = entry.to_h.transform_keys(&:to_sym).slice(*KEYS)
        status = given[:status].presence&.to_sym || :complete
        unless STATUSES.include?(status)
          raise ArgumentError, "astryx_component_chat_tool_calls status: #{given[:status].inspect} is not one of " \
                               "#{STATUSES.map(&:inspect).join(", ")}"
        end

        Call.new(**given, status:)
      end

      # Several calls: the header over the list, on Poetry's collapsible.
      def group
        collapsible = Poetry::Ui::Collapsible::Component.new(open: expanded, class: css(:group),
                                                             "data-slot": "astryx-component-chat-tool-calls-group",
                                                             content_class: css(:panel))
        render(collapsible) do |disclosure|
          disclosure.with_trigger(compose: true) do |wiring|
            content_tag(:button, header_parts, type: "button", class: css(:header), **wiring)
          end
          element_tag(:div, safe_join(entries.map { call_markup(it) }), **element_attributes(:list))
        end
      end

      # Both of the header's faces: the latest call (shown while closed) and
      # the wrench with the label (shown while open), then the count and the
      # chevron. The stylesheet shows the face aria-expanded names.
      def header_parts
        latest = entries.last
        closed = [ status_markup(latest), cut(latest.name, :name) ]
        closed << cut(latest.target, :target) unless latest.target.nil?
        open = [ element_tag(:span, icon(:wrench, :group_glyph), **element_attributes(:group_icon)),
                 element_tag(:span, group_label, **element_attributes(:label)) ]
        count = element_tag(:span, safe_join([ icon(:wrench, :count_glyph),
                                               element_tag(:span, entries.size.to_s,
                                                           **element_attributes(:count_number)) ]),
                            **element_attributes(:count))
        safe_join(closed + open + [ count, chevron ])
      end

      def group_label
        label.presence || t("community.astryx_component_chat_tool_calls.group_label",
                            count: entries.size, default: "%{count} tool calls")
      end

      # One call: its row, or, with result detail, a collapsible whose
      # trigger is the row and whose panel is the detail.
      def call_markup(entry)
        return element_tag(:div, row_parts(entry), **element_attributes(:row)) if entry.result_detail.nil?

        collapsible = Poetry::Ui::Collapsible::Component.new(class: css(:call), content_class: css(:detail),
                                                             "data-slot": "astryx-component-chat-tool-calls-call")
        render(collapsible) do |disclosure|
          disclosure.with_trigger(compose: true) do |wiring|
            content_tag(:button, row_parts(entry, chevron: true), type: "button", class: css(:toggle), **wiring)
          end
          entry.result_detail
        end
      end

      def row_parts(entry, chevron: false)
        parts = [ status_markup(entry), cut(entry.name, :name) ]
        parts << node_badge(entry.node) unless entry.node.nil?
        parts << cut(entry.target, :target) unless entry.target.nil?
        parts << stats(entry) unless [ entry.additions, entry.deletions, entry.stats ].all?(&:nil?)
        if !entry.duration.nil? && entry.status == :complete
          parts << element_tag(:span, entry.duration.to_s, **element_attributes(:duration))
        end
        parts << self.chevron if chevron
        safe_join(parts)
      end

      # The status's glyph, and its words for assistive tech. A failed
      # call's message is the icon's title.
      def status_markup(entry)
        words = render(Community::AstryxComponentVisuallyHidden::Component.new) { announcement(entry) }
        attrs = { "data-status" => entry.status.to_s }
        attrs["title"] = entry.error_message.to_s if entry.status == :error && !entry.error_message.nil?
        element_tag(:span, status_glyph(entry.status) + words, **element_attributes(:status, attrs))
      end

      # A check or a cross once the call has finished; until then the
      # spinner, hidden from assistive tech, which hears the words instead.
      def status_glyph(status)
        return icon(ICONS.fetch(status), :status_glyph) if ICONS.key?(status)

        render(Community::AstryxComponentSpinner::Component.new(size: :sm, shade: :subtle, "aria-hidden": "true"))
      end

      def announcement(entry)
        if entry.status == :error && !entry.error_message.nil?
          return t("community.astryx_component_chat_tool_calls.error", message: entry.error_message.to_s,
                                                                       default: "Error: %{message}")
        end

        t("community.astryx_component_chat_tool_calls.status.#{entry.status}",
          default: { pending: "Pending", running: "Running", complete: "Complete", error: "Failed" }
                     .fetch(entry.status))
      end

      def node_badge(node)
        badge = Poetry::Ui::Badge::Component.new(variant: :secondary, title: node.to_s, class: css(:node))
        render(badge) { cut(node, :node_label) }
      end

      def stats(entry)
        parts = []
        parts << element_tag(:span, "+#{entry.additions}", **element_attributes(:additions)) unless entry.additions.nil?
        parts << element_tag(:span, "-#{entry.deletions}", **element_attributes(:deletions)) unless entry.deletions.nil?
        parts << entry.stats unless entry.stats.nil?
        element_tag(:span, safe_join(parts), **element_attributes(:stats))
      end

      def chevron
        element_tag(:span, icon(:"chevron-down", :chevron_glyph), **element_attributes(:chevron))
      end

      def icon(name, element) = render(Poetry::Ui::Icon::Component.new(name:, class: css(element)))

      # Text that cuts itself with an ellipsis, set in its own direction when
      # it is in one script, so its start is what stays.
      def cut(text, element)
        text = text.to_s
        direction = text_direction(text)
        attrs = direction ? { "dir" => direction, "data-directed" => "" } : {}
        element_tag(:span, text, **element_attributes(element, attrs))
      end

      def text_direction(text)
        return "ltr" unless text.match?(RTL_LETTER)

        text.each_char.any? { it.match?(/\p{L}/) && !it.match?(RTL_LETTER) } ? nil : "rtl"
      end
    end
  end
end
