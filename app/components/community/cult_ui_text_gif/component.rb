# frozen_string_literal: true

module Community
  module CultUiTextGif
    # Text that shows an animated image through its letters: the text is
    # drawn in a fallback colour first, the controller loads the image in
    # the background and, once it has loaded, clips it to the glyphs over a
    # transparent fill, with the colour change eased over
    # transition_duration milliseconds. When the image fails to load the
    # text stays in the fallback colour. The size, weight and font are
    # data attributes on the text, so a control on the page can change them,
    # the text and the image at runtime.
    #
    # Adapted from cult-ui's text-gif (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Changed
    # here: the image is preloaded by the controller, and the fallback
    # colour is the theme's foreground rather than black.
    #
    # @example A heading over an animated image
    #   <%= cult_ui_text_gif(text: "Headings", gif_url: "https://media.giphy.com/media/fnglNFjBGiyAFtm6ke/giphy.gif", size: :xl) %>
    # @example A serif price in a theme colour while it loads
    #   <%= cult_ui_text_gif(text: "$49", gif_url: "https://media.giphy.com/media/9Pmfazv34l7aNIKK05/giphy.gif",
    #                        size: :xxl, font: :serif, fallback_color: "var(--chart-2)") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_text_gif

      # The type steps, smallest to largest; default is the md step.
      SIZES = %i[default xxs xs sm md lg xl xxl xll xxxl].freeze
      # The weights; default is bold. Base, normal and medium add no class
      # and take the weight the page inherits, as in the original.
      WEIGHTS = %i[default thin base normal medium semi bold black].freeze
      # The fonts; default is the page's own sans.
      FONTS = %i[default serif mono].freeze

      AGENT_RULES = [
        "text: is the words and gif_url: the image they are cut from; both are required. Pick size: for the look.",
        "fallback_color: takes any CSS colour, theme tokens such as var(--chart-1) included, and defaults to the " \
        "foreground. With an id:, a control on the page changes the text at once: data-cult-ui-text-gif-for: the " \
        "id and data-cult-ui-text-gif-option: text, gif_url, size, weight or font."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-text-gif" do
            register
            value :gif_url
            value :text
            value :size
            value :weight
            value :font
            value :fallback_color
            value :transition_duration
          end
        end
        on :text do
          controller(:"community--cult-ui-text-gif") { target :text }
        end
      end

      option :text, :string, doc: "The words to draw."
      option :gif_url, :string, doc: "The address of the image shown through the words."
      option :size, :symbol, default: :default, doc: "The type step, :xxs to :xxxl; :default matches :md."
      option :weight, :symbol, default: :default, doc: "The weight: :thin, :semi, :bold or :black; :default is bold."
      option :font, :symbol, default: :default, doc: "The font: :default is the page's sans, :serif or :mono."
      option :fallback_color, :string, default: "var(--foreground)",
                                       doc: "The words' colour until the image has loaded, and when it fails: any CSS colour."
      option :transition_duration, :integer, default: 300, doc: "Milliseconds the colour change takes."

      validates :text, presence: true
      validates :gif_url, presence: true
      validates :size, inclusion: { in: SIZES }
      validates :weight, inclusion: { in: WEIGHTS }
      validates :font, inclusion: { in: FONTS }

      part "cult-ui-text-gif", "The inline box holding the words; class: and other attributes land here"
      part "cult-ui-text-gif-text", "The words, with the image clipped to them once it has loaded",
           states: { "data-loaded" => { condition: "once the image has loaded", values: %w[true] } }

      def call
        element_tag(:div, element_tag(:span, text, **text_attributes), **root_attributes)
      end

      private

      def text_attributes
        element_attributes(:text, { "data-size" => size, "data-weight" => weight, "data-font" => font })
      end
    end
  end
end
