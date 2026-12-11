# frozen_string_literal: true

module Community
  module AstryxComponentChatMessageBubble
    # The bubble of a chat message: Poetry's bubble with the sender's
    # surface, an optional name row above it and an optional metadata row
    # below, both aligned with the bubble's text. Used inside a chat message
    # (astryx_component_chat_message), it takes the sender's side and the
    # message's density from it; used alone it is an assistant's bubble at
    # balanced density. variant: :filled paints the surface, :ghost keeps
    # the padding and drops the fill and the block padding. group: :first,
    # :middle or :last tightens the corners on the sender's side for a run
    # of bubbles from one sender. width: replaces the default cap of
    # max(80%, 280px).
    #
    # It renders a wrapper with display: contents, so the name row, the
    # bubble and the metadata row are items of the message's body column.
    #
    # Adapted from Astryx's ChatMessageBubble (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Chat/ChatMessageBubble.tsx and ChatContext.tsx at
    # v0.7.22. The original's context, which hands the sender and density
    # to the bubble, is the enclosing message's data attributes here.
    #
    # @example A user's run of bubbles, the last with a time
    #   <%= astryx_component_chat_message(sender: :user) do %>
    #     <%= astryx_component_chat_message_bubble(group: :first) { "I pushed the changes." } %>
    #     <%= astryx_component_chat_message_bubble(group: :last) do |bubble| %>
    #       <% bubble.with_metadata { "Read · 9:15 AM" } %>
    #       Can you review them?
    #     <% end %>
    #   <% end %>
    # @example A full-width ghost reply
    #   <%= astryx_component_chat_message(sender: :assistant) do %>
    #     <%= astryx_component_chat_message_bubble(variant: :ghost, width: "100%") { "Looks good. Ship it." } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_chat_message_bubble

      VARIANTS = %i[filled ghost].freeze
      GROUPS = %i[first middle last].freeze

      # A width: a number of pixels, or a length with a unit, or a keyword.
      WIDTH = /\A(?:\d+(?:\.\d+)?(?:px|%|rem|em|vw|ch)|auto|fit-content|min-content|max-content)\z/

      AGENT_RULES = [
        "Put it inside astryx_component_chat_message: the message's sender and density style it.",
        "Put name: on the first bubble of a message and the metadata on its last.",
        "variant: :ghost with width: \"100%\" lets custom content span the message column."
      ].freeze

      requires_content "the bubble's content: text or any markup"

      renders_one :metadata, doc: "A line below the bubble, aligned with its text (a time, a status). " \
                                  "Shown as given."

      style :variant, default: :filled, variants: VARIANTS,
                      doc: "filled paints the sender's surface; ghost has no fill and no block padding."

      option :name, :string, doc: "The sender's name above the bubble, aligned with its text. " \
                                  "Moves a message's avatar down to line up with it."
      option :group, :symbol, doc: "Position in a run of bubbles from one sender: first, middle or last. " \
                                   "Tightens the corners on the sender's side."
      option :width, ActiveModel::Type::Value.new,
             doc: "The bubble's width: a number of pixels, a length (\"100%\", \"20rem\") or a keyword. " \
                  "Replaces the default cap of max(80%, 280px)."

      validates :group, inclusion: { in: GROUPS }, allow_nil: true

      part "astryx-component-chat-message-bubble", "The wrapper (display: contents) holding the name row, " \
                                                   "the bubble and the metadata row",
           states: {
             "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) },
             "data-group" => { condition: "when group: is set", values: GROUPS.map(&:to_s) },
             "data-astryx-component-chat-message-bubble-width" => "set when width: is given: the name of its <style> block"
           }
      part "astryx-component-chat-message-bubble-name", "The name row above the bubble (data-chat-name)"
      part "astryx-component-chat-message-bubble-surface", "Poetry's bubble, the filled or ghost surface"
      part "astryx-component-chat-message-bubble-metadata", "The metadata row below the bubble"

      # Reads the block first, so the slot it fills is known, and raises
      # without content.
      # @api private
      def before_render
        content
        ensure_content!
      end

      # The wrapper: the width's <style> block, the name row, the bubble and
      # the metadata row.
      # @api private
      def call
        element_tag(:div, safe_join([ width_block, name_row, bubble, metadata_row ]), **root_attributes)
      end

      # The root's attributes: the variant, the group and the width's scope.
      def root_attributes
        attrs = { "data-variant" => variant.to_s }
        attrs["data-group"] = group.to_s if group.present?
        attrs["data-astryx-component-chat-message-bubble-width"] = width_scope if width_css
        super(attrs)
      end

      private

      def name_row
        return if name.blank?

        element_tag(:div, name, **element_attributes(:name, { "data-chat-name" => "" }))
      end

      def bubble
        poetry_variant = variant.to_sym == :ghost ? :ghost : :secondary
        render(Poetry::Ui::Bubble::Component.new(variant: poetry_variant, class: css(:surface))) { content }
      end

      def metadata_row
        return unless metadata? && metadata.to_s.present?

        element_tag(:div, metadata, **element_attributes(:metadata))
      end

      # The width as a CSS length, or nil when none is given or the value is
      # not a number or a length from WIDTH.
      def width_css
        return @width_css if defined?(@width_css)

        @width_css = case width
        when Numeric then width.positive? ? "#{width}px" : nil
        when String then width.strip.then { _1 if _1.match?(WIDTH) }
        end
        Rails.logger.warn("astryx_component_chat_message_bubble refused width: #{width.inspect[0, 40]}") if width && !@width_css
        @width_css
      end

      def width_scope = @width_scope ||= Digest::SHA256.hexdigest(width_css)[0, 12]

      # The <style> block for the width: replaces the default cap. The
      # value passed WIDTH, so nothing in it can end the declaration.
      def width_block
        return unless width_css

        sheet = "[data-astryx-component-chat-message-bubble-width=\"#{width_scope}\"] > [data-slot=\"bubble\"] " \
                "{ width: #{width_css}; max-width: none; }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- the value is held to WIDTH
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no session to keep one in.
      def style_nonce
        helpers.content_security_policy_nonce if helpers.respond_to?(:content_security_policy_nonce)
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
