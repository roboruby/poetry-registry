# frozen_string_literal: true

module Community
  module SupabaseRealtimeChatNextjs
    # A chat room: the stored history rendered on the server, grouped so a
    # sender's name and time head only the first of their consecutive
    # messages, the current user's own messages on the right in the primary
    # bubble, an empty state, and a message field whose send button slides
    # in once there is text. In the browser the controller joins the
    # room's Supabase Realtime broadcast channel over its websocket (the
    # Phoenix protocol, no client library), appends what arrives and what
    # the user sends, keeps the list scrolled to the bottom, and dispatches
    # community--supabase-realtime-chat-nextjs:message for each new message
    # so the host can store it. Without project_url: and publishable_key:
    # it opens no connection and the chat is local to the page.
    #
    # Adapted from Supabase UI's realtime-chat-nextjs (Apache-2.0,
    # Copyright Supabase), https://github.com/supabase/supabase. The
    # Supabase client and its hooks are not part of the port.
    #
    # @example A room with its stored history
    #   <%= supabase_realtime_chat_nextjs(room_name: "room-#{room.id}", username: current_user.name,
    #         messages: room.messages.map(&:to_chat), project_url: ENV["SUPABASE_URL"],
    #         publishable_key: ENV["SUPABASE_PUBLISHABLE_KEY"]) %>
    class Component < Poetry::Core::Component
      helper :supabase_realtime_chat_nextjs

      Message = Data.define(:id, :content, :name, :created_at)

      AGENT_RULES = [
        "username: is the host's current user's name, read on the server; messages whose user name equals it render as own messages.",
        "messages: are hashes of id, content, user: { name: } and created_at (or createdAt), an ISO 8601 string or a Time.",
        "project_url: and publishable_key: are the Supabase project's URL and publishable (anon) key; without both, no connection opens.",
        "Store messages by listening for community--supabase-realtime-chat-nextjs:message (event.detail.message) and posting them to a host route."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--supabase-realtime-chat-nextjs" do
            register
            value :username
            value :room, from: :room_name
            value :url, from: :project_url
            value :key, from: :publishable_key
          end
        end
        on(:messages) { controller(:"community--supabase-realtime-chat-nextjs") { target :messages } }
        on(:empty) { controller(:"community--supabase-realtime-chat-nextjs") { target :empty } }
        on(:list) { controller(:"community--supabase-realtime-chat-nextjs") { target :list } }
        on(:template) { controller(:"community--supabase-realtime-chat-nextjs") { target :template } }
        on(:field) { controller(:"community--supabase-realtime-chat-nextjs") { target :field } }
        on(:send) { controller(:"community--supabase-realtime-chat-nextjs") { target :send } }
        on :form do
          controller(:"community--supabase-realtime-chat-nextjs") { action :submit, on: :submit }
        end
        on :input do
          controller :"community--supabase-realtime-chat-nextjs" do
            target :input
            action :refresh, on: :input
          end
        end
      end

      option :room_name, :string, required: true, doc: "The room to join; each room is a separate chat (the Realtime channel name)."
      option :username, :string, required: true, doc: "The current user's name, from the host's session."
      option :messages, ActiveModel::Type::Value.new, default: [],
                                                     doc: "The stored history: hashes of id, content, user: { name: } and created_at."
      option :project_url, :string, doc: "The Supabase project URL (https://<ref>.supabase.co); with publishable_key:, the chat goes live."
      option :publishable_key, :string, doc: "The project's publishable (anon) key, sent to Realtime from the browser."

      part "supabase-realtime-chat-nextjs", "The chat: the message list over the form"
      part "supabase-realtime-chat-nextjs-messages", "The scrolling message area"
      part "supabase-realtime-chat-nextjs-empty", "The line shown while there are no messages"
      part "supabase-realtime-chat-nextjs-message", "One message row",
           states: { "data-own" => { condition: "always - true on the current user's messages", values: %w[true false] } }
      part "supabase-realtime-chat-nextjs-header", "The sender's name and time, on the first of their consecutive messages"
      part "supabase-realtime-chat-nextjs-bubble", "The message text"
      part "supabase-realtime-chat-nextjs-form", "The message field and the send button"
      part "supabase-realtime-chat-nextjs-send", "The send button, shown while connected with text in the field"

      private

      def live? = project_url.present? && publishable_key.present?

      # Keeps the field id unique when a page shows several chats.
      def form_namespace = @form_namespace ||= poetry_instance_id("supabase-realtime-chat-nextjs").tr("-", "_")

      # The history as the original merges it: one row per id, oldest first.
      def rows
        @rows ||= Array(messages).filter_map { normalize(it) }.uniq(&:id).sort_by { it.created_at || Time.at(0) }
      end

      def normalize(raw)
        hash = raw.respond_to?(:to_h) ? raw.to_h.with_indifferent_access : return
        user = hash[:user].respond_to?(:to_h) ? hash[:user].to_h.with_indifferent_access : {}
        Message.new(id: hash[:id].to_s, content: hash[:content].to_s, name: (user[:name] || hash[:username]).to_s,
                    created_at: parse_time(hash[:created_at] || hash[:createdAt]))
      end

      def parse_time(value)
        return value.in_time_zone if value.respond_to?(:in_time_zone) && !value.is_a?(String)
        return if value.blank?

        Time.zone.parse(value.to_s)
      rescue ArgumentError
        nil
      end

      def header?(index) = index.zero? || rows[index - 1].name != rows[index].name

      # One row; the template the controller clones is the same row with empty text.
      def message_row(message, header:)
        own = message.name == username && message.name.present?
        element_tag(:div, "data-slot": "supabase-realtime-chat-nextjs-message", "data-own": own.to_s,
                          "data-id": message.id, "data-user": message.name, class: css(:row)) do
          tag.div(class: css(:item)) do
            tag.div(class: css(:column)) do
              safe_join([ (header_tag(message) if header), tag.div(message.content, "data-slot": "supabase-realtime-chat-nextjs-bubble", class: css(:bubble)) ])
            end
          end
        end
      end

      def header_tag(message)
        time = message.created_at
        tag.div("data-slot": "supabase-realtime-chat-nextjs-header", class: css(:header)) do
          safe_join([ tag.span(message.name, class: css(:name), "data-field": "name"),
                      tag.time(time&.strftime("%I:%M %p"), datetime: time&.iso8601, class: css(:time), "data-field": "time") ])
        end
      end

      def template_row = message_row(Message.new(id: "", content: "", name: "", created_at: nil), header: true)

      def empty_text = t("community.supabase_realtime_chat_nextjs.empty", default: "No messages yet. Start the conversation!")

      def placeholder_text = t("community.supabase_realtime_chat_nextjs.placeholder", default: "Type a message...")

      def send_label = t("community.supabase_realtime_chat_nextjs.send", default: "Send")

      def message_label = t("community.supabase_realtime_chat_nextjs.message", default: "Message")

      def messages_label = t("community.supabase_realtime_chat_nextjs.messages", default: "Messages")
    end
  end
end
