# frozen_string_literal: true

module Community
  module CultUiCollabAvatar
    # A round avatar showing a person's initials, tinted by one colour: a
    # soft gradient fill, a thin ring and a top sheen, with the initials in
    # the colour itself. It fades and scales in once when it appears.
    #
    # Adapted from cult-ui's collab-avatar (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The tints
    # are mixed from the one colour in CSS, so any CSS colour works.
    #
    # @example A collaborator
    #   <%= cult_ui_collab_avatar(name: "Alex Kim", color: "#7928CA", size: 32) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_collab_avatar

      AGENT_RULES = [
        "name: is required; the avatar is an image named by it and shows its initials.",
        "color: is any CSS colour, a token by default; size: is a width in pixels."
      ].freeze

      option :name, :string, doc: "The person's name; the initials come from it and it names the avatar for assistive technology."
      option :color, :string, default: "var(--primary)", doc: "The tint, any CSS colour."
      option :size, :integer, default: 24, doc: "The width and height, in pixels."

      validates :name, presence: true
      validates :size, numericality: { greater_than: 0 }

      part "cult-ui-collab-avatar", "The round avatar"
      part "cult-ui-collab-avatar-initials", "The initials, hidden from assistive technology"

      private

      # Two words give their first letters; one word gives its first two.
      def initials
        words = name.to_s.split
        letters = words.size >= 2 ? words.first(2).map { it[0] }.join : words.first.to_s[0, 2]
        letters.upcase
      end

      def font_size = (size * 0.38).round(3)

      def root_style
        "--cult-ui-collab-avatar-color: #{color}; width: #{size}px; height: #{size}px; font-size: #{font_size}px"
      end
    end
  end
end
