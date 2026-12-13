# frozen_string_literal: true

module Community
  module KiboUiAvatarStack
    # A row of round avatars that overlap. Each one sits in a round box of
    # size: pixels, and every box after the first has a crescent bitten out
    # of its start edge, so a sliver of the page shows between neighbours.
    # animate: spreads the row on hover or while it holds focus.
    #
    # Adapted from Kibo UI's avatar-stack (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original wraps
    # whatever children it is given; here each avatar is a slot that renders
    # Poetry's Avatar.
    #
    # @example Four avatars, spreading on hover
    #   <%= kibo_ui_avatar_stack(animate: true) do |stack| %>
    #     <% stack.with_avatar(src: "/people/ada.jpg", label: "Ada Lovelace") %>
    #     <% stack.with_avatar(label: "Grace Hopper") %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_avatar_stack

      AGENT_RULES = [
        "Each avatar is with_avatar(src:, label:, initials:): label: is the person's name and the avatar's " \
        "accessible name; initials: is the fallback under the photo and defaults to the label's first letters.",
        "size: is the diameter of every avatar in pixels (40 by default); the crescent that bites into each " \
        "avatar after the first scales with it.",
        "animate: true spreads the row on hover; without it the stack stays overlapped."
      ].freeze

      REQUIRED_SLOTS = { avatar: "at least one avatar" }.freeze

      renders_many :avatars,
                   doc: "One avatar: src: (the photo), label: (the person's name), initials: (the fallback, " \
                        "defaulting to the label's first letters); a block replaces the initials.",
                   renders: lambda { |label: nil, src: nil, initials: nil, &block|
                     entries << { label: label, src: src, body: block, initials: initials }
                     nil
                   }

      style :animate, variants: :boolean, default: false,
                      doc: "Spreads the row on hover: the overlap closes up to nothing and the avatars glide apart."

      option :size, :integer, default: 40, doc: "The diameter of each avatar, in pixels."

      validates :size, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 512 }

      part "kibo-ui-avatar-stack", "The row", states: {
        "data-animate" => { condition: "always - animate:", values: %w[true false] }
      }
      part "kibo-ui-avatar-stack-item", "The round box holding one avatar, with the crescent mask after the first"

      # The root's attributes: the size and the animate state over the core default.
      def root_attributes
        super("data-animate" => animate.to_s, "data-size" => size.to_s)
      end

      # Runs the block that gives the avatars.
      def before_render
        avatars?
      end

      private

      def entries = @entries ||= []

      def item_attributes = element_attributes(:item, {})

      # The avatar's fallback: the block, the initials given, or the label's first letters.
      def fallback(entry)
        return capture(&entry[:body]) if entry[:body]

        entry[:initials].presence || entry[:label].to_s.split.first(2).filter_map { _1[0] }.join.upcase
      end

      # A block that sets the size as a custom property for the items to read. It is a <style> element
      # carrying the page's Content Security Policy nonce and built from one integer; a host with no
      # policy gets it without a nonce.
      def size_rule
        sheet = "[data-slot=\"kibo-ui-avatar-stack\"][data-size=\"#{size}\"] { --kibo-ui-avatar-stack-size: #{size}px; }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- built from one integer
      end

      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
