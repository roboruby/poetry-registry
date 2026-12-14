# frozen_string_literal: true

module Community
  module ReuiAlert
    # An inline callout for a status or a message: an optional icon, a
    # title, a description and a row of actions, in one of six variants. The
    # block yields the alert and its parts, each rendered where it is
    # written: alert.title, alert.description and alert.action. An icon is a
    # poetry_icon written first. A title and a description stack beside the
    # icon; an action row sits to the right of the text from sm up and under
    # it below sm.
    #
    # Adapted from ReUI's alert (MIT, Copyright (c) 2025 Keenthemes Inc),
    # https://github.com/keenthemes/reui.
    #
    # @example A success alert with an icon
    #   <%= reui_alert(variant: :success) do |alert| %>
    #     <%= poetry_icon(name: :"circle-check") %>
    #     <%= alert.title { "Saved" } %>
    #     <%= alert.description { "Your changes are live." } %>
    #   <% end %>
    # @example A message with buttons on its right
    #   <%= reui_alert do |alert| %>
    #     <%= poetry_icon(name: :"shield-check") %>
    #     <%= alert.description { "Update your password and enable 2FA." } %>
    #     <%= alert.action do %>
    #       <%= poetry_button(variant: :outline, size: :xs) { "Dismiss" } %>
    #       <%= poetry_button(size: :xs) { "Update" } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :reui_alert

      requires_content "the parts: alert.title, alert.description and alert.action, after an optional icon"

      VARIANTS = %i[default destructive info success warning invert].freeze

      AGENT_RULES = [
        "The block yields the alert: write an optional poetry_icon first, then alert.title { }, " \
        "alert.description { } and alert.action { } where they should appear. An alert can hold any of them alone.",
        "Pick the variant by intent: info, success, warning and destructive name a state; invert is a dark " \
        "notice on a light page. Buttons in alert.action are poetry_button with size: :xs.",
        "The alert is announced as an assertive role=alert whatever the variant: do not use it for content that " \
        "is on the page from the start."
      ].freeze

      style :variant, default: :default, required: true, variants: VARIANTS,
                      doc: "The intent. default is a card; info, success, warning and destructive are a faint " \
                           "tint with a border and a coloured icon; invert is the foreground on the background."

      part "reui-alert", "The alert itself: a grid with role=alert",
           states: { "data-variant" => { condition: "always - variant:", values: VARIANTS.map(&:to_s) } }
      part "reui-alert-title", "alert.title: the heading line, one line long"
      part "reui-alert-description", "alert.description: the message under the title"
      part "reui-alert-action", "alert.action: the row of buttons, right of the text from sm up"

      # Raises without a block.
      # @api private
      def before_render
        ensure_content!
      end

      # The alert: the block's parts in a div.
      # @api private
      def call
        element_tag(:div, content.to_s, **root_attributes)
      end

      # The root's attributes: the variant, and the alert role.
      def root_attributes
        super("data-variant" => variant.to_s, "role" => "alert")
      end

      # The heading line.
      #
      # @param attributes [Hash] the div's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the title
      def title(**attributes, &block) = part_tag(:title, attributes, &block)

      # The message.
      #
      # @param attributes [Hash] the div's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the description
      def description(**attributes, &block) = part_tag(:description, attributes, &block)

      # The row of actions, usually poetry buttons.
      #
      # @param attributes [Hash] the div's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the action row
      def action(**attributes, &block) = part_tag(:action, attributes, &block)

      private

      # The block's markup in the part's div, the caller's classes merged
      # after its own.
      def part_tag(part, attributes, &block)
        inner = block ? helpers.capture(&block) : ""
        attributes = attributes.transform_keys(&:to_s)
        given = attributes.delete("class")
        element_tag(:div, inner, **element_attributes(part, { "class" => classnames(css(part), given) }.merge(attributes)))
      end
    end
  end
end
