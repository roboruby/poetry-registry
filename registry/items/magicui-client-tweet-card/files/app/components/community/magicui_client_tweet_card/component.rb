# frozen_string_literal: true

require "net/http"
require "json"
require "cgi/escape"

module Community
  module MagicuiClientTweetCard
    # A tweet card that loads its tweet by id. The tweet is fetched on the
    # server at render time from X's syndication endpoint (the one
    # react-tweet's useTweet reaches), cached, and drawn by the
    # magicui-tweet-card component: the author's picture, name, badge and
    # handle, the linked text, and the photos, video or link-card image.
    # When the fetch fails (a timeout, a deleted or private tweet, a bad
    # id) it shows "Tweet not found" in a bordered box as wide as its
    # column, as the original does, or the block when the host passes one.
    #
    # Adapted from Magic UI's client-tweet-card (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example
    #   <%= magicui_client_tweet_card(id: "1668408059125702661") %>
    #   <%= magicui_client_tweet_card(id: params[:tweet_id]) do %>
    #     <p>That tweet is gone.</p>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_client_tweet_card

      AGENT_RULES = [
        "Pass id: (the tweet's numeric id); the server fetches the tweet at render time and caches it in Rails.cache for an hour.",
        "On any failure it renders Tweet not found in a box as wide as its column, or the block when one is given.",
        "api_url: replaces the syndication address with your own JSON endpoint answering the syndication tweet, bare or under \"data\"."
      ].freeze

      SYNDICATION = "https://cdn.syndication.twimg.com/tweet-result"
      TIMEOUT = 3
      DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"

      option :id, :string, doc: "The tweet's numeric id."
      option :api_url, :string, doc: "Your own address for the tweet's JSON, in place of X's syndication endpoint."
      option :play_video, :boolean, default: true, doc: "false shows a video tweet's poster as a photo instead of the video."
      option :expires_in, ActiveModel::Type::Value.new, default: 1.hour, doc: "How long a fetched tweet stays in Rails.cache."
      option :logo, :string, doc: "The mark in the corner, passed to the tweet card: \"twitter\" (the bird, its default) or \"x\"."

      part "magicui-client-tweet-card", "The tweet card's root (its parts keep the magicui-tweet-card names), or the Tweet not found box"
      part "magicui-client-tweet-card-not-found", "The Tweet not found heading"

      # The tweet card with the fetched tweet's fields, or the fallback.
      # @api private
      def call
        fields = tweet_fields
        return content if fields.nil? && content?
        return not_found if fields.nil?

        render Community::MagicuiTweetCard::Component.new(**fields, **{ logo: logo.presence }.compact, **card_attributes)
      end

      private

      # The original's Tweet not found: a bordered box as wide as its column
      # (size-full), not the tweet card's 512 px card.
      def not_found
        heading = element_tag(:h3, "Tweet not found", **element_attributes(:not_found))
        element_tag(:div, heading, **root_attributes)
      end

      def card_attributes
        Poetry::Core::HTML::Attributes.merged(html_attributes.except(:class), { data: { slot: root_slot } })
          .symbolize_keys.merge(class: @html_attributes[:class]).compact
      end

      # The syndication JSON mapped onto the tweet card's options, or nil.
      def tweet_fields
        tweet = fetched_tweet
        return unless tweet.is_a?(Hash) && tweet["__typename"] != "TweetTombstone" && tweet["user"].is_a?(Hash)

        user = tweet["user"]
        video = tweet["video"].is_a?(Hash) ? tweet["video"] : nil
        mp4 = Array(video&.dig("variants")).find { _1["type"] == "video/mp4" }&.dig("src")
        photos = Array(tweet["photos"]).map { { url: _1["url"], width: _1["width"], height: _1["height"] } }
        aspect = Array(video&.dig("aspectRatio")).presence || [ 16, 9 ]
        photos = [ { url: video["poster"], width: aspect[0], height: aspect[1] } ] if video && photos.empty? && !play_video && video["poster"]
        {
          name: user["name"],
          screen_name: user["screen_name"],
          avatar_src: user["profile_image_url_https"],
          verified: user["verified"] || user["is_blue_verified"] || false,
          url: "https://x.com/#{user["screen_name"]}/status/#{tweet["id_str"]}",
          text: display_text(tweet),
          photos:,
          video: (play_video && mp4) ? { src: mp4, poster: video["poster"] } : nil,
          card_image: tweet.dig("card", "binding_values", "thumbnail_image_large", "image_value", "url")
        }.compact
      end

      # The text inside display_text_range (which leaves out the trailing
      # media link, as react-tweet does), t.co links expanded, entities unescaped.
      def display_text(tweet)
        text = tweet["text"].to_s
        from, to = tweet["display_text_range"]
        text = text.chars[from.to_i...(to || text.length).to_i].join if to
        Array(tweet.dig("entities", "urls")).each { text = text.gsub(_1["url"], _1["expanded_url"]) if _1["url"] && _1["expanded_url"] }
        CGI.unescapeHTML(text).strip
      end

      def fetched_tweet
        address = tweet_address or return
        cache = defined?(Rails.cache) ? Rails.cache : nil
        return load_json(address) unless cache

        cache.fetch("magicui_client_tweet_card/#{address}", expires_in:, skip_nil: true) { load_json(address) }
      end

      def tweet_address
        return api_url if api_url.present?
        return unless id.to_s.match?(/\A\d{1,20}\z/)

        "#{SYNDICATION}?id=#{id}&token=#{token}"
      end

      # GETs the address with a short timeout; nil on any failure, which it
      # announces as error.magicui_client_tweet_card for a host to subscribe to.
      def load_json(address)
        uri = URI(address)
        response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                                   open_timeout: TIMEOUT, read_timeout: TIMEOUT) { _1.get(uri.request_uri) }
        raise "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

        json = JSON.parse(response.body)
        json.is_a?(Hash) && json.key?("data") ? json["data"] : json
      rescue StandardError => error
        ActiveSupport::Notifications.instrument("error.magicui_client_tweet_card", id:, url: address, error:)
        nil
      end

      # react-tweet's getToken: ((id / 1e15) * PI).toString(36) with zeros
      # and the point removed. The digits follow V8's shortest radix form.
      def token
        value = id.to_i / 1e15 * Math::PI
        whole = value.floor
        fraction = value - whole
        delta = [ 0.5 * (value.next_float - value), 0.0.next_float ].max
        digits = +""
        while fraction >= delta
          fraction *= 36
          delta *= 36
          digit = fraction.floor
          fraction -= digit
          digits << DIGITS[digit]
          next unless (fraction > 0.5 || (fraction == 0.5 && digit.odd?)) && fraction + delta > 1

          loop do
            if digits.empty?
              whole += 1
              break
            end
            up = DIGITS.index(digits[-1]) + 1
            if up < 36
              digits[-1] = DIGITS[up]
              break
            end
            digits.chop!
          end
          break
        end
        "#{whole.to_s(36)}#{digits}".gsub(/0+/, "")
      end
    end
  end
end
