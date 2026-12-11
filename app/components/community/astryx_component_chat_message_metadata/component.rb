# frozen_string_literal: true

module Community
  module AstryxComponentChatMessageMetadata
    # The metadata line of a chat message: a timestamp, the block's footer
    # content (a model name, copy and rating buttons) and a delivery status
    # with its icon, in one row of 12/20 muted text, a "·" between the parts
    # that are there. The row runs from the start for an assistant's message
    # and from the end for a user's, by the enclosing chat message's
    # data-sender; it renders nothing when it has no timestamp, no footer
    # and no status. A status of :error is in the destructive text colour
    # and :sending pulses (not under reduced motion).
    #
    # The labels (Sending, Sent, Delivered, Read, Failed) and the
    # "Message <status>" name come from the locale under
    # community.astryx_component_chat_message_metadata, in English by
    # default.
    #
    # Adapted from Astryx's ChatMessageMetadata (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Chat/ChatMessageMetadata.tsx at v0.7.22.
    #
    # @example A read user message with a time
    #   <%= astryx_component_chat_message(sender: :user) do |message| %>
    #     <% message.with_metadata { astryx_component_chat_message_metadata(timestamp: "2:31 PM", status: :read) } %>
    #     Thanks, that fixed it.
    #   <% end %>
    # @example A footer between the time and the status
    #   <%= astryx_component_chat_message_metadata(timestamp: "2:32 PM", status: :sent) { "Claude Opus 4.6" } %>
    class Component < Poetry::Core::Component
      helper :astryx_component_chat_message_metadata

      STATUSES = %i[sending sent delivered read error].freeze

      # Per status: the glyph and the label's key and English.
      CONFIG = {
        sending: { glyph: :clock, label: "Sending" },
        sent: { glyph: :check, label: "Sent" },
        delivered: { glyph: :"check-check", label: "Delivered" },
        read: { glyph: :"check-check", label: "Read" },
        error: { glyph: :"circle-x", label: "Failed" }
      }.freeze

      AGENT_RULES = [
        "Put it in a bubble's metadata slot (bubble.with_metadata) or a chat message's: the sender is read from the message.",
        "timestamp: is the time as text; the block is the footer (a model name, icon buttons with their own labels).",
        "A status needs no label of its own: it shows its icon and word, and names itself \"Message <status>\"."
      ].freeze

      option :timestamp, ActiveModel::Type::Value.new, doc: "The time: text or markup, at the start of the row."
      option :status, :symbol, doc: "The delivery status: sending, sent, delivered, read or error."

      validates :status, inclusion: { in: STATUSES }, allow_nil: true

      part "astryx-component-chat-message-metadata", "The row (renders nothing when empty); it reverses " \
                                                     "inside a user's chat message"
      part "astryx-component-chat-message-metadata-status", "The status: its icon and label",
           states: { "data-status" => { condition: "when status: is set", values: STATUSES.map(&:to_s) } }

      # Reads the footer once, so an empty row can be skipped.
      # @api private
      def before_render
        footer_content
      end

      # Whether there is anything to show.
      # @api private
      def render?
        timestamp_shown? || footer_shown? || status.present?
      end

      # The row: timestamp, footer and status with a "·" between the parts
      # that are present.
      # @api private
      def call
        parts = []
        parts << element_tag(:span, timestamp) if timestamp_shown?
        parts << footer_content if footer_shown?
        parts << status_part if status.present?
        row = parts.flat_map.with_index { |part, index| index.zero? ? [ part ] : [ separator, part ] }
        element_tag(:div, safe_join(row), **root_attributes)
      end

      private

      def footer_content = @footer_content ||= content

      def timestamp_shown? = timestamp.to_s.strip.present?

      def footer_shown? = footer_content.to_s.strip.present?

      def separator = element_tag(:span, "·")

      def status_part
        label = status_label
        attrs = element_attributes(:status, {
          "data-status" => status.to_s,
          "title" => label,
          "aria-label" => t("community.astryx_component_chat_message_metadata.message", status: label.downcase,
                                                                                       default: "Message %{status}")
        })
        glyph = render(Poetry::Ui::Icon::Component.new(name: CONFIG.fetch(status.to_sym)[:glyph], class: css(:glyph)))
        element_tag(:span, safe_join([ glyph, element_tag(:span, label) ]), **attrs)
      end

      def status_label
        config = CONFIG.fetch(status.to_sym)
        t("community.astryx_component_chat_message_metadata.#{status}", default: config[:label])
      end
    end
  end
end
