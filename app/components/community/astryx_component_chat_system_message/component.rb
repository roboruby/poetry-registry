# frozen_string_literal: true

module Community
  module AstryxComponentChatSystemMessage
    # A system line in a chat thread: a notice, a join, a status change or a
    # date, centred in 12/20 muted text with no avatar, bubble or sender.
    # variant: :default is the plain centred row (an optional icon, set with
    # message.with_icon, goes before the words in an inline row with a 6px
    # gap); variant: :divider is a full-width row with a rule either side of
    # the words, for a date or a section break (it draws no icon). It has no
    # live role: a list that announces what is added to it announces this.
    #
    # Adapted from Astryx's ChatSystemMessage (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Chat/ChatSystemMessage.tsx at v0.7.22. The divider
    # variant composes Poetry's field separator, in the divider restyle.
    #
    # @example A notice with an icon, and a date divider
    #   <%= astryx_component_chat_system_message do |message| %>
    #     <% message.with_icon { poetry_icon(name: :"user-plus", class: "astryx-component-icon-sm") } %>
    #     Alex joined the conversation
    #   <% end %>
    #   <%= astryx_component_chat_system_message(variant: :divider) { "March 15, 2026" } %>
    class Component < Poetry::Core::Component
      helper :astryx_component_chat_system_message

      VARIANTS = %i[default divider].freeze

      AGENT_RULES = [
        "Use :divider for a date or a section break and :default for a factual notice; keep the text short.",
        "An icon is set with message.with_icon and never carries the meaning alone; the divider variant shows none."
      ].freeze

      requires_content "the message: a short text or markup"

      renders_one :icon, doc: "An icon before the words of a default message, which shows it at the " \
                              "caller's size (class: \"astryx-component-icon-sm\"). Not shown in a divider."

      style :variant, default: :default, variants: VARIANTS,
                      doc: "default is a centred notice; divider puts a rule either side of the words."

      part "astryx-component-chat-system-message", "The row; data-variant says which variant it is",
           states: { "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) } }
      part "astryx-component-chat-system-message-icon", "The icon's box, before the words (default only)"
      part "astryx-component-chat-system-message-content", "The icon and the words in an inline row (default only)"

      # Reads the block first, so the icon slot it fills is known, and
      # raises without content.
      # @api private
      def before_render
        content
        ensure_content!
      end

      # The row.
      # @api private
      def call
        element_tag(:div, divider? ? divider : message, **root_attributes)
      end

      # The root's attributes: the variant.
      def root_attributes
        super({ "data-variant" => variant.to_s })
      end

      private

      def divider? = variant.to_sym == :divider

      def divider
        render(Poetry::Ui::FieldSeparator::Component.new) { content }
      end

      def message
        icon_box = element_tag(:span, icon, **element_attributes(:icon)) if icon?
        element_tag(:span, safe_join([ icon_box, content ]), **element_attributes(:content))
      end
    end
  end
end
