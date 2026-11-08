# frozen_string_literal: true

module Community
  module MagicuiAvatarCircles
    # A row of overlapping circular avatars, each a link to a profile that
    # opens in a new tab, followed by an optional "+N" circle for the people
    # not shown.
    #
    # Adapted from Magic UI's avatar-circles (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Three people and twelve more
    #   <%= magicui_avatar_circles(people: [{ image_url: "/a.png", profile_url: "https://example.com/a" }], num_people: 12) %>
    class Component < Poetry::Core::Component
      helper :magicui_avatar_circles

      AGENT_RULES = [
        "people: is an array of hashes with image_url: and profile_url:; num_people: is the count of people not shown, and the +N circle appears only above zero.",
        "Avatar images are never bundled: pass image URLs."
      ].freeze

      option :people, ActiveModel::Type::Value.new, default: [].freeze, doc: "The people shown: an array of { image_url:, profile_url: } hashes."
      option :num_people, :integer, default: 0, doc: "How many more people there are; shown as a +N circle when above zero."
      option :count_href, :string, doc: "Makes the +N circle a link to this URL."

      part "magicui-avatar-circles", "The overlapping row"
      part "magicui-avatar-circles-avatar", "One avatar image"
      part "magicui-avatar-circles-count", "The +N overflow circle"

      private

      def entries
        Array(people).each_with_index.map do |person, index|
          person = person.to_h.symbolize_keys
          { image_url: person[:image_url], profile_url: person[:profile_url], alt: "Avatar #{index + 1}" }
        end
      end

      def count? = num_people.to_i.positive?
    end
  end
end
