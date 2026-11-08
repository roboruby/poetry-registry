# frozen_string_literal: true

module Community
  module MagicuiVideoText
    # A video clipped to the shape of a line of text: an SVG text mask over a
    # muted looping video, with the words kept as screen-reader text. The
    # element fills its parent, so give it a height.
    #
    # Adapted from Magic UI's video-text (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A hero title
    #   <%= magicui_video_text(src: "/hero.mp4", text: "Poetry", class: "h-40") %>
    class Component < Poetry::Core::Component
      helper :magicui_video_text

      AGENT_RULES = [
        "The element is size-full: put it in a parent with a height, or pass a height class.",
        "text: (or the block) is the mask and the accessible text; keep it short, one line."
      ].freeze

      option :src, :string, doc: "The video address."
      option :text, :string, doc: "The words the video shows through; the block works too."
      option :tag_name, :string, default: "div", doc: "The element to render (div, h1, ...)."
      option :autoplay, :boolean, default: true, doc: "Whether the video starts by itself."
      option :muted, :boolean, default: true, doc: "Whether the video is muted."
      option :loop, :boolean, default: true, doc: "Whether the video loops."
      option :preload, :string, default: "auto", doc: "auto, metadata or none."
      option :font_size, :string, default: "20", doc: "Text size; a number means viewport-width units (vw), or any CSS length."
      option :font_weight, :string, default: "bold", doc: "Font weight of the mask text."
      option :text_anchor, :string, default: "middle", doc: "SVG text-anchor."
      option :dominant_baseline, :string, default: "middle", doc: "SVG dominant-baseline."
      option :font_family, :string, default: "sans-serif", doc: "Font family of the mask text."

      part "magicui-video-text", "The root"
      part "magicui-video-text-mask", "The masked layer holding the video"

      private

      def words = (text.presence || content.to_s).strip

      def size = font_size.to_s.match?(/\A[\d.]+\z/) ? "#{font_size}vw" : font_size.to_s

      def mask_url
        svg = "<svg xmlns='http://www.w3.org/2000/svg' width='100%' height='100%'>" \
              "<text x='50%' y='50%' font-size='#{size}' font-weight='#{font_weight}' " \
              "text-anchor='#{text_anchor}' dominant-baseline='#{dominant_baseline}' " \
              "font-family='#{font_family}'>#{ERB::Util.html_escape(words)}</text></svg>"
        "url(\"data:image/svg+xml,#{ERB::Util.url_encode(svg)}\")"
      end

      def mask_style
        m = mask_url
        "mask-image: #{m}; -webkit-mask-image: #{m}; mask-size: contain; -webkit-mask-size: contain; " \
          "mask-repeat: no-repeat; -webkit-mask-repeat: no-repeat; mask-position: center; -webkit-mask-position: center"
      end
    end
  end
end
