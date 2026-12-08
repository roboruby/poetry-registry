# frozen_string_literal: true

module Community
  module AssistantUiConversationMap
    # The thread-backed conversation map: the host's messages projected into
    # turns (a user message and the assistant messages answering it), each
    # turn a tick on the merged conversation map rail
    # (Community::AssistantUiElementsConversationMap), titled by what it asked
    # and previewed by what it answered. In the browser, the controller
    # scroll-spies the thread viewport (the nearest scrollable ancestor of the
    # "message_<id>" elements, or the element whose DOM id viewport: names,
    # or the page itself when the thread scrolls with the page):
    # the turn crossing the reading line is active and the turns on screen are
    # deepened. A tick's click scrolls only that viewport, smoothly, to the
    # turn's first message, and dispatches
    # community--assistant-ui-conversation-map:select with {id}.
    #
    # A message is {id:, role:, parts:, status:, attachments:}, symbol or
    # string keys; parts keep their type: ("text", "tool-call", "reasoning",
    # "image", "file").
    #
    # Adapted from @assistant-ui/conversation-map (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example In a gutter beside the thread
    #   <%= assistant_ui_conversation_map(messages: messages) %>
    # @example Inside the thread viewport, as the original places it
    #   <%= assistant_ui_conversation_map(messages: messages, sticky: true, side: :left) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_conversation_map

      CONTROLLER = :"community--assistant-ui-conversation-map"
      MAP_STYLE = Community::AssistantUiElementsConversationMap::Style
      TITLE_LENGTH = 72
      PREVIEW_LENGTH = 240
      SIDES = %i[right left].freeze

      AGENT_RULES = [
        "messages: is the thread in order, [{id:, role:, parts:, status:, attachments:}]; each message's root has DOM id message_<id>.",
        "Place it in a full-height gutter beside the thread viewport, or with sticky: true as the first child inside the viewport; the controller finds the viewport from the message elements."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :members, from: :member_pairs
            value :viewport, from: :viewport_id
            value :active_bar, from: :active_bar_class
            value :in_view_bar, from: :in_view_bar_class
            value :rest_bar, from: :rest_bar_class
          end
        end
      end

      option :messages, ActiveModel::Type::Value.new, default: [], doc: "The thread's messages, in order."
      option :side, :symbol, default: :right, doc: "Which side of the thread the rail sits on: right or left (the card opens toward the thread)."
      option :viewport, :string, doc: "The DOM id of the thread's scroll viewport; defaults to the messages' nearest scrollable ancestor, else the page."
      option :sticky, :boolean, default: false,
                                doc: "true places it as the original does: the first child inside the thread viewport, a zero-height strip stuck to its top with the rail laid over the thread's edge at the viewport's height."

      validates :side, inclusion: { in: SIDES }

      part "assistant-ui-conversation-map", "The gutter holding the rail, or the sticky strip; the controller's root",
           states: { "data-side" => "right or left", "data-placement" => "gutter or sticky" }
      part "assistant-ui-conversation-map-rail", "With sticky: true, the rail's box over the thread's edge, as tall as the viewport"

      # The projection, public for tests and hosts that want the titles.
      def entries = @entries ||= turns.map { describe(_1) }

      def self.cut_at_word(text, limit)
        return text if text.length <= limit

        head = text[0, limit]
        boundary = head.rindex(" ")
        boundary && boundary > limit / 2.0 ? head[0, boundary] : head
      end

      private

      def rows = @rows ||= Array(messages).map { _1.to_h.with_indifferent_access }

      # A user message opens a turn; assistant messages join the turn before
      # (or open the first one); other roles are skipped.
      def turns
        @turns ||= rows.each_with_object([]) do |message, list|
          role = message[:role].to_s
          next unless %w[user assistant].include?(role)

          if role == "user" || list.empty? then list << [ message ]
          else list.last << message
          end
        end
      end

      def describe(members)
        head = members.first
        summary = summary_of(head)
        answer = members.drop(1).find { summary_of(_1)[:has_text] }
        preview = answer ? summary_of(answer)[:answer_preview] : summary[:question_preview]
        { id: head[:id].to_s, title: summary[:title], preview: preview.presence }.compact
      end

      def summary_of(message) = (@summaries ||= {})[message[:id]] ||= summarize(message)

      def summarize(message)
        parts = Array(message[:parts]).map { _1.to_h.with_indifferent_access }
        attachments = Array(message[:attachments]).map { _1.to_h.with_indifferent_access }
        types = parts.map { _1[:type].to_s }
        tools = parts.select { _1[:type].to_s == "tool-call" }.map { _1[:tool_name].to_s }
        image = types.include?("image") || attachments.any? { _1[:type].to_s == "image" }
        file = types.include?("file") || attachments.any? { _1[:type].to_s == "file" }

        text = parts.select { _1[:type].to_s == "text" }.map { _1[:text].to_s }.join("\n").strip
        lines = text.split("\n").map { _1.sub(/\A[\s#>*`-]+/, "").strip }.reject(&:empty?)

        label = if tools.size == 1 then tools.first
        elsif tools.size > 1 then "#{tools.size} tool calls"
        elsif types.include?("reasoning") then "Reasoning"
        elsif image then "Image"
        elsif file then "File"
        elsif parts.size + attachments.size > 0 then "Attachment"
        else message[:role].to_s == "user" ? "Message" : "Response"
        end

        first = lines.first.to_s
        title = self.class.cut_at_word(first, TITLE_LENGTH)
        {
          has_text: !text.empty?,
          title: title.presence || label,
          answer_preview: lines.join(" ").strip[0, PREVIEW_LENGTH],
          question_preview: [ first[title.length..].to_s, *lines.drop(1) ].join(" ").strip[0, PREVIEW_LENGTH]
        }
      end

      # [[message id, turn head id], ...] in thread order: the controller walks
      # them top to bottom, as the original walks [data-message-id].
      def member_pairs = turns.flat_map { |members| members.map { [ _1[:id].to_s, members.first[:id].to_s ] } }

      def viewport_id = viewport.to_s

      def placement = sticky ? "sticky" : "gutter"

      # The merged map's bar tiers, so the controller sets exactly the classes
      # the map renders.
      def active_bar_class = class_names(MAP_STYLE.css(:bar), MAP_STYLE.css(:bar_active))
      def in_view_bar_class = class_names(MAP_STYLE.css(:bar), MAP_STYLE.css(:bar_idle), MAP_STYLE.css(:bar_in_view))
      def rest_bar_class = class_names(MAP_STYLE.css(:bar), MAP_STYLE.css(:bar_idle), MAP_STYLE.css(:bar_rest))

      def map
        Community::AssistantUiElementsConversationMap::Component.new(
          entries:, active_id: entries.first&.dig(:id), visible_ids: [], side: side == :right ? :left : :right
        )
      end
    end
  end
end
