# frozen_string_literal: true

require "net/http"
require "cgi"

module Community
  module KiboUiGlimpse
    # Reads the title, description and image a page announces about itself,
    # for the card's options. Call it from a controller or a job, never while
    # a view renders, and cache the answer: it makes a network request.
    #
    # Adapted from Kibo UI's glimpse server helper (MIT, Copyright (c) 2023
    # Present shadcnblocks), https://github.com/shadcnblocks/kibo.
    #
    #   Community::KiboUiGlimpse::Metadata.fetch("https://github.com/rails/rails")
    #   # => { title: "...", description: "...", image: "https://..." }
    module Metadata
      TITLE = %r{<title[^>]*>([^<]+)</title>}
      OG_TITLE = /<meta[^>]*property="og:title"[^>]*content="([^"]+)"/
      DESCRIPTION = /<meta[^>]*name="description"[^>]*content="([^"]+)"/
      OG_DESCRIPTION = /<meta[^>]*property="og:description"[^>]*content="([^"]+)"/
      OG_IMAGE = /<meta[^>]*property="og:image"[^>]*content="([^"]+)"/

      MAX_BYTES = 512 * 1024
      MAX_REDIRECTS = 3
      TIMEOUT = 5

      module_function

      # The page's title, description and image, each nil when the page does
      # not give it. Nil when the address is not http(s), the page cannot be
      # reached in time, or it does not answer 200.
      def fetch(url, redirects: MAX_REDIRECTS)
        uri = URI.parse(url.to_s)
        return unless uri.is_a?(URI::HTTP) && uri.host

        response, body = get(uri)
        if response.is_a?(Net::HTTPRedirection) && response["location"]
          return if redirects.zero?

          return fetch(URI.join(uri, response["location"]).to_s, redirects: redirects - 1)
        end
        return unless response.is_a?(Net::HTTPSuccess)

        parse(body.force_encoding(Encoding::UTF_8).scrub)
      rescue URI::Error, SocketError, SystemCallError, Timeout::Error, OpenSSL::SSL::SSLError, Net::ProtocolError
        nil
      end

      # The three fields of a page's HTML.
      def parse(html)
        {
          title: pick(html, TITLE, OG_TITLE),
          description: pick(html, DESCRIPTION, OG_DESCRIPTION),
          image: pick(html, OG_IMAGE)
        }
      end

      def pick(html, *patterns)
        patterns.each do |pattern|
          found = html[pattern, 1]
          return CGI.unescapeHTML(found.strip) if found
        end
        nil
      end

      # One request: the response and its body, cut off at MAX_BYTES.
      def get(uri)
        Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                                            open_timeout: TIMEOUT, read_timeout: TIMEOUT) do |http|
          http.request(Net::HTTP::Get.new(uri, "User-Agent" => "Mozilla/5.0 (link preview)")) do |response|
            body = +""
            if response.is_a?(Net::HTTPSuccess)
              response.read_body do |chunk|
                body << chunk
                break if body.bytesize >= MAX_BYTES
              end
            end
            return [ response, body ]
          end
        end
      end
    end
  end
end
