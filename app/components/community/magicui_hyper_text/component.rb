# frozen_string_literal: true

module Community
  module MagicuiHyperText
    # A line of text in a monospace face, uppercase, that scrambles its
    # letters and resolves them left to right into the real text. The
    # server renders the real text, so the page is right before any script
    # runs and for anyone who reads it without motion; the controller
    # scrambles on load (after a delay) or when scrolled into view, and
    # again on hover. Reduced motion leaves the text as it is.
    #
    # Adapted from Magic UI's hyper-text (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A heading that scrambles when it scrolls into view
    #   <%= magicui_hyper_text(text: "Hello world", as: :h2, start_on_view: true) %>
    class Component < Poetry::Core::Component
      helper :magicui_hyper_text

      TAGS = %i[article div h1 h2 h3 h4 h5 h6 li p section span].freeze

      AGENT_RULES = [
        "text: is the real text, shown at once by the server; the scramble is decoration on top.",
        "character_set: is a string of the letters the scramble draws from, uppercase A to Z when blank."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-hyper-text" do
            register
            value :duration
            value :delay
            value :start_on_view
            value :animate_on_hover
            value :characters, from: :character_set
            action :hover, on: :mouseenter
          end
        end
        on :letter do
          controller(:"community--magicui-hyper-text") { target :letter }
        end
      end

      option :text, :string, required: true, doc: "The text to show and scramble."
      option :as, :symbol, default: :div, doc: "The element: article, div, h1 to h6, li, p, section or span."
      option :duration, :integer, default: 800, doc: "How long the scramble runs, in milliseconds."
      option :delay, :integer, default: 0, doc: "Milliseconds to wait before the first scramble."
      option :start_on_view, :boolean, default: false, doc: "Waits to scramble until the text scrolls into view."
      option :animate_on_hover, :boolean, default: true, doc: "Scrambles again when the pointer enters."
      option :character_set, :string, default: ("A".."Z").to_a.join, doc: "The letters the scramble draws from."

      validates :as, inclusion: { in: TAGS }

      part "magicui-hyper-text", "The text element"
      part "magicui-hyper-text-letter", "One letter, in a monospace face"

      private

      def letters = text.to_s.chars

      def letter_class(char) = class_names(css(:letter), ("w-3" if char == " "))
    end
  end
end
