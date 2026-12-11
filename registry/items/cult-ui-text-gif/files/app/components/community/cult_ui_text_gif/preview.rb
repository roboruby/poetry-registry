# frozen_string_literal: true

module Community
  module CultUiTextGif
    class Preview < Poetry::Core::Preview::Base
      GIF = "https://media.giphy.com/media/3zvbrvbRe7wxBofOBI/giphy.gif"

      def default = render_component(text: "TextGif", gif_url: GIF, size: :xl)
      def heading = render_component(text: "Headings", gif_url: "https://media.giphy.com/media/fnglNFjBGiyAFtm6ke/giphy.gif", size: :xl)
      def price = render_component(text: "$49", gif_url: "https://media.giphy.com/media/9Pmfazv34l7aNIKK05/giphy.gif", size: :xxl)
      def serif = render_component(text: "Serif", gif_url: GIF, size: :lg, font: :serif)
      def mono = render_component(text: "Mono", gif_url: GIF, size: :lg, font: :mono, weight: :black)
    end
  end
end
