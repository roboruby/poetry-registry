# frozen_string_literal: true

module Community
  module MotionPrimitivesTextMorph
    # Text that morphs into new text: the letters both texts share glide on
    # a spring from where they were to where they now sit, letters that
    # leave fade out where they stood, and new letters fade in. The server
    # renders the text at rest, one aria-hidden box per letter with the
    # whole text as the element's aria-label. The letters move when the text
    # changes: through a Turbo morph, a script setting
    # data-community--motion-primitives-text-morph-text-value, or the
    # control: element (a text field it follows as you type, or a button
    # whose press moves to the next of texts:). Reduced motion swaps the text
    # at once.
    #
    # Adapted from motion-primitives/text-morph (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives. The original
    # takes the text as children from React state and moves the letters with
    # motion's layoutId; this one takes text:, and the controller plays the
    # same layout move (measure, swap, spring back) through poetry-motion's
    # engine.
    #
    # @example A button that toggles its label
    #   <%= poetry_button(id: "next") do %>
    #     <%= motion_primitives_text_morph(text: "Continue", as: :span, texts: %w[Continue Confirm], control: "next") %>
    #   <% end %>
    # @example A heading that follows a field
    #   <%= motion_primitives_text_morph(text: "Craft", control: "title-field", class: "text-5xl font-medium") %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_text_morph

      TAGS = %i[div h1 h2 h3 h4 h5 h6 li p span].freeze

      AGENT_RULES = [
        "text: is the real text, rendered by the server and read whole by screen readers; the letters are decoration.",
        "Inside a button or other inline content use as: :span. Change the text with a Turbo morph, the text value " \
        "attribute, or control: (the id of a text field to follow, or of a button that steps through texts:)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-text-morph" do
            register
            value :text
            value :texts, from: :texts_json
            value :control, from: :control_id
          end
        end
      end

      option :text, :string, required: true, doc: "The text shown."
      option :as, :symbol, default: :p, doc: "The element: div, h1 to h6, li, p or span."
      option :texts, ActiveModel::Type::Value.new, doc: "Texts a press of the control: button steps through in turn."
      option :control, :string, doc: "The id of a text field whose value it follows, or of a button that steps through texts:."

      validates :as, inclusion: { in: TAGS }

      part "motion-primitives-text-morph", "The text element; aria-label carries the whole text"
      part "motion-primitives-text-morph-char", "One letter's box, keyed by data-char (the letter, lowercased, and its count)"

      def root_attributes
        super("aria-label" => text.to_s)
      end

      # Each letter with its key: the letter lowercased and how many times
      # it has come so far, so a shared letter keeps its key across texts.
      #
      # @return [Array<Array(String, String)>] [key, label] pairs
      def characters
        counts = Hash.new(0)
        text.to_s.chars.map do |char|
          lower = char.downcase
          counts[lower] += 1
          [ "#{lower}#{counts[lower]}", char == " " ? " " : char ]
        end
      end

      private

      def texts_json = Array(texts).map(&:to_s).to_json

      def control_id = control.to_s
    end
  end
end
