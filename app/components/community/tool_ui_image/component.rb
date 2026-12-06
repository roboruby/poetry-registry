# frozen_string_literal: true

module Community
  module ToolUiImage
    # An image in a bordered card: the picture at the chosen proportions, and
    # below it a title and the source it came from with a round icon (or the
    # source's initial). The picture links to href, the source row to the
    # source's url; only http, https and relative links are followed.
    #
    # Adapted from tool-ui's image (MIT, Copyright (c) 2026 AgentbaseAI Inc.),
    # https://github.com/assistant-ui/assistant-ui.
    #
    # @example A picture an assistant found
    #   <%= tool_ui_image(src: photo.url, alt: photo.alt, title: photo.title, href: photo.page_url, source: "Unsplash") %>
    class Component < Poetry::Core::Component
      helper :tool_ui_image

      RATIOS = { "auto" => "min-h-[160px]", "1:1" => "aspect-square", "4:3" => "aspect-[4/3]", "16:9" => "aspect-video", "9:16" => "aspect-[9/16]" }.freeze
      FITS = %i[cover contain].freeze

      AGENT_RULES = [
        "src: and alt: are required; alt: describes the picture for people who cannot see it.",
        "href: and source_url: must be http, https or a relative path; anything else is dropped."
      ].freeze

      option :src, :string, required: true, doc: "The image address."
      option :alt, :string, required: true, doc: "What the image shows, for accessibility."
      option :title, :string, doc: "A title below the image."
      option :href, :string, doc: "Where the picture links to."
      option :source, :string, doc: "Where the image is from, such as a site's name or domain."
      option :source_url, :string, doc: "Where the title and source row link to; without it the row is plain text."
      option :source_icon, :string, doc: "A small round icon address for the source."
      option :ratio, :string, default: "auto", doc: "The frame's proportions: auto, 1:1, 4:3, 16:9 or 9:16."
      option :fit, :symbol, default: :cover, doc: "How the image fills the frame: cover or contain."
      option :locale, :string, default: "en-US", doc: "The language of the card's text."

      validates :ratio, inclusion: { in: RATIOS.keys }
      validates :fit, inclusion: { in: FITS }

      part "tool-ui-image", "The article root"
      part "tool-ui-image-frame", "The frame holding the picture"
      part "tool-ui-image-meta", "The title and source row"

      private

      def ratio_class = RATIOS.fetch(ratio)

      # http, https and relative links only.
      def safe(url)
        candidate = url.to_s.strip
        return if candidate.empty? || candidate.match?(/[\u0000-\u001F\u007F]/) || candidate.start_with?("//")
        return candidate if candidate.start_with?("/", "./", "../", "?", "#")

        uri = URI.parse(candidate)
        candidate if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end

      def page_href = safe(href)

      # The row links only when the source has a url, as the original's does.
      def source_href = safe(source_url)

      def source_icon_src = safe(source_icon)

      def initial = source.to_s.strip[0].to_s.upcase

      def meta? = title.present? || source.present? || source_icon_src
    end
  end
end
