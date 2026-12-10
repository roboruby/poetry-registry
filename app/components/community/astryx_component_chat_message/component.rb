# frozen_string_literal: true

module Community
  module AstryxComponentChatMessage
    # One message of a chat: the sender's avatar beside a column of the
    # sender's name, the body (bubbles, tool calls, images, any content)
    # and a metadata line. sender: places it: an assistant's message sits
    # at the start, a user's at the end with its avatar on the end side,
    # and a system message is centred at 90% of the width with no avatar,
    # name or metadata. density: sets the gap between the avatar and the
    # column and between the body's children.
    #
    # It renders an <article> named by the visible name, or "Message from
    # <sender>" without one, holding Poetry's message row: the avatar in
    # its avatar part, the name in its header, the metadata in its footer.
    # The avatar sits at the top of the row, 20px lower when something in
    # the body carries data-chat-name (a bubble's name row), so it lines
    # up with that name. The root publishes data-sender and data-density
    # for the bubble, metadata and list items to read.
    #
    # Adapted from Astryx's ChatMessage (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Chat/ChatMessage.tsx, ChatContext.tsx and
    # chatMessage.vars.stylex.ts at v0.7.22. The original's context, which
    # hands sender and density to the parts inside, is the root's data
    # attributes here, and its density inherited from a message list is
    # density: passed by the list.
    #
    # @example An assistant's reply with its avatar, name and a time
    #   <%= astryx_component_chat_message(sender: :assistant, name: "Astra") do |message| %>
    #     <% message.with_avatar { poetry_avatar(label: "Astra") { "A" } } %>
    #     <% message.with_metadata { tag.span("2:31 PM", class: "text-xs/5 text-muted-foreground") } %>
    #     <%= poetry_bubble(variant: :secondary) { "Here is the summary you asked for." } %>
    #   <% end %>
    # @example A user's message, and a system line
    #   <%= astryx_component_chat_message(sender: :user) do %>
    #     <%= poetry_bubble(variant: :secondary) { "Thanks, merging it now." } %>
    #   <% end %>
    #   <%= astryx_component_chat_message(sender: :system) do %>
    #     <%= tag.span("Conversation archived", class: "text-xs/5 text-muted-foreground") %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_chat_message

      SENDERS = %i[assistant user system].freeze
      DENSITIES = %i[compact balanced spacious].freeze

      AGENT_RULES = [
        "sender: is required: :assistant sits at the start, :user at the end, :system centred with no avatar, " \
        "name or metadata.",
        "The block is the body: bubbles, tool calls, images or text. Raw content sits flush with the column's edge.",
        "name: labels the message for assistive tech; without one it is \"Message from <sender>\".",
        "with_avatar takes the sender's avatar; with_metadata takes the time or status line, shown as given."
      ].freeze

      requires_content "the message body: bubbles, tool calls, images or text"

      renders_one :avatar, doc: "The sender's avatar beside the column, at the top of the row. Not shown for a " \
                                "system message."
      renders_one :metadata, doc: "Below the body: a time, a status or the model that answered. " \
                                  "Not shown for a system message."

      style :sender, required: true, variants: SENDERS,
                     doc: "Who sent it: assistant (start side), user (end side) or system (centred, no avatar, " \
                          "name or metadata)."
      style :density, default: :balanced, variants: DENSITIES,
                      doc: "The avatar's gap (6, 8 or 12px, with an avatar) and the gap between the body's " \
                           "children (2, 4 or 6px)."

      option :name, :string, doc: "The sender's name above the body, which labels the message. Not shown for a " \
                                  "system message."

      part "astryx-component-chat-message", "The <article>, named by the visible name or by \"Message from <sender>\"; " \
                                            "Poetry's message row is its child",
           states: {
             "data-sender" => { condition: "always", values: SENDERS.map(&:to_s) },
             "data-density" => { condition: "always", values: DENSITIES.map(&:to_s) }
           }
      part "astryx-component-chat-message-name", "The sender's name inside Poetry's message-header, the target of " \
                                                 "the article's aria-labelledby"
      part "astryx-component-chat-message-body", "The block's content in a column, aligned to the sender's side"

      # Reads the block first, so the slots it fills are known, and raises
      # without a body.
      # @api private
      def before_render
        content
        ensure_content!
      end

      # The article holding Poetry's message row.
      # @api private
      def call
        element_tag(:article, row, **root_attributes)
      end

      # The root's attributes: the sender and density, the fallback label,
      # and the visible name as its label when there is one.
      def root_attributes
        attrs = { "data-sender" => sender.to_s, "data-density" => density.to_s, "aria-label" => fallback_label }
        attrs["aria-labelledby"] = name_id if shown_name
        super(attrs)
      end

      private

      def system? = sender.to_sym == :system

      # Poetry's message row: the avatar, the name in the header, the body,
      # the metadata in the footer. A user's message is the end side.
      def row
        message = Poetry::Ui::Message::Component.new(align: sender.to_sym == :user ? :end : :start, class: css(:row))
        render(message) do |parts|
          parts.with_avatar { shown_avatar } if shown_avatar
          parts.with_header { element_tag(:div, shown_name, **element_attributes(:name, { "id" => name_id })) } if shown_name
          parts.with_footer { shown_metadata } if shown_metadata
          element_tag(:div, content, **element_attributes(:body))
        end
      end

      # The avatar's markup, or nil for a system message or an empty slot.
      def shown_avatar
        return @shown_avatar if defined?(@shown_avatar)

        @shown_avatar = (avatar.to_s.presence if avatar? && !system?)
      end

      # The metadata's markup, or nil for a system message or an empty slot.
      def shown_metadata
        return @shown_metadata if defined?(@shown_metadata)

        @shown_metadata = (metadata.to_s.presence if metadata? && !system?)
      end

      # The name, or nil for a system message or a blank name.
      def shown_name = (name.presence unless system?)

      def name_id = @name_id ||= "#{poetry_instance_id("astryx-component-chat-message")}-name"

      def fallback_label
        t("community.astryx_component_chat_message.message_from", sender: sender.to_s,
                                                                  default: "Message from %{sender}")
      end
    end
  end
end
