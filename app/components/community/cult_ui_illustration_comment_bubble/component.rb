# frozen_string_literal: true

module Community
  module CultUiIllustrationCommentBubble
    # A comment bubble: the commenter's round avatar and name, the devices
    # they are on as small glyphs, and the comment text, on a card surface
    # with a layered shadow. A cursor slot draws after the body, inside the
    # bubble, for an illustration cursor. A `<code>` in the body is drawn as
    # a small chip. The avatar ring is the given colour at 40%.
    #
    # Adapted from Cult UI's illustration-comment-bubble (MIT, Copyright (c)
    # 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # glyphs are that source's own. The original's forced font is dropped so
    # the bubble wears the theme's font, and with no photo the avatar shows
    # the name's initials instead of a third-party avatar service's picture.
    #
    # @example A comment from a desktop
    #   <%= cult_ui_illustration_comment_bubble(user: "Jane", device_icons: %i[desktop phone]) { "Ship it behind a flag first." } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_illustration_comment_bubble

      # The four glyphs, 16 by 16, filled with the current colour.
      ICONS = {
        phone: "M5.25 0C3.73122 0 2.5 1.23122 2.5 2.75V13.25C2.5 14.7688 3.73122 16 5.25 16H10.75C12.2688 16 13.5 14.7688 13.5 13.25V2.75C13.5 1.23122 12.2688 0 10.75 0H5.25ZM4 2.75C4 2.05964 4.55964 1.5 5.25 1.5H10.75C11.4404 1.5 12 2.05964 12 2.75V13.25C12 13.9404 11.4404 14.5 10.75 14.5H5.25C4.55964 14.5 4 13.9404 4 13.25V2.75ZM6.25 4.75C6.80228 4.75 7.25 4.30228 7.25 3.75C7.25 3.19772 6.80228 2.75 6.25 2.75C5.69772 2.75 5.25 3.19772 5.25 3.75C5.25 4.30228 5.69772 4.75 6.25 4.75Z",
        compass: "M14.5 8C14.5 11.5899 11.5899 14.5 8 14.5C4.41015 14.5 1.5 11.5899 1.5 8C1.5 4.41015 4.41015 1.5 8 1.5C11.5899 1.5 14.5 4.41015 14.5 8ZM16 8C16 12.4183 12.4183 16 8 16C3.58172 16 0 12.4183 0 8C0 3.58172 3.58172 0 8 0C12.4183 0 16 3.58172 16 8ZM12.5925 3.40746L8.75908 4.93074L6.01936 6.0194L4.9307 8.75912L3.40742 12.5926L7.24089 11.0693L9.9806 9.98064L11.0693 7.24092L12.5925 3.40746ZM9.25 8C9.25 8.69036 8.69036 9.25 8 9.25C7.30964 9.25 6.75 8.69036 6.75 8C6.75 7.30964 7.30964 6.75 8 6.75C8.69036 6.75 9.25 7.30964 9.25 8Z",
        desktop: "M0 2C0 1.44772 .447715 1 1 1H15C15.5523 1 16 1.44772 16 2V10.5C16 11.0523 15.5523 11.5 15 11.5H8.75V14.5H9.75H10.5V16H9.75H6.25H5.5V14.5H6.25H7.25V11.5H1C.447714 11.5 0 11.0523 0 10.5V2ZM1.5 2.5V10H14.5V2.5H1.5Z",
        chrome: "M8.53216 11.3333L6.77086 14.3839C3.76871 13.8094 1.5 11.1696 1.5 8C1.5 6.86643 1.79018 5.80063 2.3003 4.87284L5.006 9.55925C5.56913 10.6383 6.69854 11.375 8 11.375C8.18107 11.375 8.35881 11.3607 8.53216 11.3333ZM10.8505 9.80787L8.14234 14.4985C11.6665 14.4228 14.5 11.5423 14.5 8C14.5 7.2549 14.3746 6.53909 14.1438 5.8725L10.6201 5.8725C11.0921 6.45305 11.375 7.19349 11.375 8C11.375 8.66509 11.1826 9.28525 10.8505 9.80787ZM8.13109 4.6275L13.5577 4.6275C12.4175 2.7524 10.355 1.5 8 1.5C6.0376 1.5 4.27831 2.36964 3.08649 3.74456L4.84694 6.79376C5.33242 5.52553 6.56104 4.625 8 4.625C8.0439 4.625 8.0876 4.62584 8.13109 4.6275ZM8 16C12.4183 16 16 12.4183 16 8C16 3.58172 12.4183 0 8 0C3.58172 0 0 3.58172 0 8C0 12.4183 3.58172 16 8 16ZM5.875 8C5.875 6.8264 6.8264 5.875 8 5.875C9.1736 5.875 10.125 6.8264 10.125 8C10.125 9.1736 9.1736 10.125 8 10.125C6.8264 10.125 5.875 9.1736 5.875 8Z"
      }.freeze

      AGENT_RULES = [
        "user: names the commenter; the block is the comment text, and a <code> in it is drawn as a chip.",
        "device_icons: is an array of phone, compass, desktop or chrome. image_url: is the avatar photo; with none the avatar shows initials.",
        "with_cursor { ... } places an illustration cursor after the body. color: is any CSS colour for the avatar ring."
      ].freeze

      renders_one :cursor, doc: "Drawn after the body, inside the bubble: an illustration cursor."

      option :user, :string, doc: "The commenter's name; it names the avatar and gives its initials."
      option :color, :string, default: "var(--primary)", doc: "The avatar ring's colour, any CSS colour, at 40%."
      option :device_icons, ActiveModel::Type::Value.new, default: [].freeze, doc: "Glyphs at the right of the header: #{ICONS.keys.join(", ")}."
      option :image_url, :string, doc: "The avatar photo's address; the initials show when it is omitted."

      validates :user, presence: true
      validate :icons_known

      part "cult-ui-illustration-comment-bubble", "The bubble"
      part "cult-ui-illustration-comment-bubble-header", "The avatar, name and device glyphs"
      part "cult-ui-illustration-comment-bubble-avatar", "The round avatar, ringed in the colour"
      part "cult-ui-illustration-comment-bubble-body", "The comment text"

      def root_attributes(**)
        super("style" => "--cult-ui-illustration-comment-bubble-color: #{color}")
      end

      private

      def icons = Array(device_icons).map(&:to_sym)

      def initials
        words = user.to_s.split
        (words.size >= 2 ? words.first(2).map { it[0] }.join : words.first.to_s[0, 2]).upcase
      end

      def icons_known
        unknown = icons - ICONS.keys
        errors.add(:device_icons, "names unknown glyphs: #{unknown.join(", ")}") if unknown.any?
      end
    end
  end
end
