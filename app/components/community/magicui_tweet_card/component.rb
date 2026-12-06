# frozen_string_literal: true

module Community
  module MagicuiTweetCard
    # A card that shows one tweet: the author's picture, name, verified badge
    # and handle, a link to the tweet under the X bird, the text with its
    # links, mentions, hashtags and cashtags linked, and the tweet's photos
    # (a snapping scroller), video (muted, looping) or link-card image. With
    # no tweet it shows "Tweet not found". The host passes the tweet's data;
    # the card fetches nothing.
    #
    # Adapted from Magic UI's tweet-card (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example
    #   <%= magicui_tweet_card(name: "Dillion", screen_name: "dillionverma", verified: true,
    #         avatar_src: "https://pbs.twimg.com/profile_images/.../w8lUXnEe_normal.jpg",
    #         url: "https://x.com/dillionverma/status/1668408059125702661",
    #         text: "Hello @reactjs #buildinpublic") %>
    class Component < Poetry::Core::Component
      helper :magicui_tweet_card

      AGENT_RULES = [
        "Pass the tweet's data (name:, screen_name:, avatar_src:, text:, url:); the card fetches nothing. Without name: and text: it renders Tweet not found.",
        "text: is plain text: URLs, @mentions, #hashtags and $cashtags become links to x.com; strip the trailing t.co media link before passing it.",
        "photos: is an array of { url:, width:, height: }; video: is { src:, poster: } with an mp4 src; card_image: is a link card's thumbnail URL, shown only without photos or video."
      ].freeze

      LOGOS = %w[twitter x].freeze
      ENTITY = /(https?:\/\/[^\s]+)|(?<![\w@])@(\w{1,15})|(?<![\w&])#([\p{L}\p{N}_]+)|(?<![\w$])\$([A-Za-z]{1,6})\b/

      option :name, :string, doc: "The author's display name."
      option :screen_name, :string, doc: "The author's handle, without the @."
      option :avatar_src, :string, doc: "The author's profile picture URL."
      option :verified, :boolean, default: false, doc: "Shows the verified badge after the name."
      option :url, :string, doc: "The tweet's address; defaults to the author's profile."
      option :text, :string, doc: "The tweet's text, plain; entities are linked on render."
      option :photos, ActiveModel::Type::Value.new, default: [].freeze, doc: "The tweet's photos: an array of { url:, width:, height: } hashes."
      option :video, ActiveModel::Type::Value.new, doc: "The tweet's video: a { src:, poster: } hash."
      option :card_image, :string, doc: "A link card's thumbnail, shown when there are no photos or video."
      option :logo, :string, default: "twitter", doc: "The mark in the corner that links to the tweet: \"twitter\" (the bird) or \"x\"."

      validates :logo, inclusion: { in: LOGOS }

      part "magicui-tweet-card", "The bordered card",
           states: { "data-not-found" => "there is no tweet: the plain not-found box" }
      part "magicui-tweet-card-header", "Avatar, name, handle and the logo that links to the tweet"
      part "magicui-tweet-card-body", "The tweet's text"
      part "magicui-tweet-card-media", "Photos, video or the link card image"
      part "magicui-tweet-card-not-found", "Shown when there is no tweet"

      # The root; with no tweet it is marked data-not-found, which turns the
      # card into the original's plain not-found box (see the style).
      def root_attributes
        found? ? super : super("data-not-found" => "true")
      end

      private

      def found? = name.present? && text.present?

      def profile_url = "https://x.com/#{screen_name}"

      def tweet_url = url.presence || profile_url

      def truncate_to(string, length)
        string.to_s.length <= length ? string.to_s : "#{string.to_s[0, length - 3]}..."
      end

      # The text split into [:text, string] and [:link, label, href] runs,
      # the work react-tweet's enrichTweet does from the API's entities.
      def segments
        runs = []
        rest = 0
        text.to_s.scan(ENTITY) do
          match = Regexp.last_match
          runs << [ :text, text[rest...match.begin(0)] ] if match.begin(0) > rest
          link, mention, hashtag, symbol = match.captures
          runs << if link then [ :link, link.sub(%r{\Ahttps?://(www\.)?}, ""), link ]
          elsif mention then [ :link, "@#{mention}", "https://x.com/#{mention}" ]
          elsif hashtag then [ :link, "##{hashtag}", "https://x.com/hashtag/#{hashtag}" ]
          else [ :link, "$#{symbol}", "https://x.com/search?q=%24#{symbol}" ]
          end
          rest = match.end(0)
        end
        runs << [ :text, text[rest..] ] if rest < text.to_s.length
        runs
      end

      def photo_list
        Array(photos).map { _1.to_h.symbolize_keys }.select { _1[:url].present? }
      end

      def video_data
        data = video.to_h.symbolize_keys
        data if data[:src].present?
      end

      def media? = photo_list.any? || video_data || card_image.present?
    end
  end
end
