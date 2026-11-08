# frozen_string_literal: true

module Community
  module ManifestChatConversation
    # A chat conversation: a card holding one message bubble per message,
    # text or image, with the sender's avatar on theirs and a sent,
    # delivered or read tick on your own. Each bubble is
    # manifest_message_bubble's.
    #
    # Adapted from Manifest UI's chat-conversation (MIT, Copyright (c) 2026
    # MNFST, Inc), https://github.com/mnfst/manifest.
    #
    # @example
    #   <%= manifest_chat_conversation(messages: [
    #         { content: "Hello!", author: "Sarah", avatar_fallback: "S", time: "10:30 AM" },
    #         { content: "Hi there!", own: true, status: :read, time: "10:31 AM" }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :manifest_chat_conversation

      AGENT_RULES = [
        "messages: is an array of hashes: content, type (:text, the default, or :image with image:), author, " \
        "avatar_fallback, avatar_url, time, own (true for the viewer's) and status (:sent, :delivered, :read).",
        "An image message's content: is its caption."
      ].freeze

      option :messages, ActiveModel::Type::Value.new, default: [].freeze,
                        doc: "The messages, oldest first: hashes of content, type, image, author, avatar_fallback, avatar_url, time, own and status."

      part "manifest-chat-conversation", "The card holding the messages"

      private

      # Each message as manifest_message_bubble's options.
      def bubbles
        Array(messages).filter_map do |message|
          next if message.blank?

          m = message.to_h.transform_keys(&:to_sym)
          own = m.key?(:own) ? m[:own] : m[:is_own]
          image = m[:type].to_s == "image"
          {
            variant: image ? :image : :text,
            text: m[:content],
            image: (m[:image] if image),
            author: m[:author],
            avatar_fallback: m[:avatar_fallback],
            avatar_url: m[:avatar_url],
            time: m[:time],
            own: own ? true : false,
            status: m[:status].presence&.to_sym
          }.compact
        end
      end
    end
  end
end
