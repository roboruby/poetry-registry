# frozen_string_literal: true

module Community
  module MagicuiText3dFlip
    # A line of text whose letters flip over in 3D, one after another, when
    # the pointer enters: each letter is a small box with the letter on its
    # front and again on the face the turn brings round. The server renders
    # the text at rest, with the whole text for screen readers and the
    # letter boxes hidden from them; the controller springs each box a
    # quarter turn toward rotate_direction:, staggered from stagger_from:,
    # holds each turned letter until the last turn lands, and then sets
    # them all back at once. Reduced motion never flips.
    #
    # Adapted from Magic UI's text-3d-flip (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The React version takes the
    # text as children and a motion transition object; this one takes text:
    # and the spring's stiffness: and damping:.
    #
    # @example A heading that flips upward, from its center out
    #   <%= magicui_text_3d_flip(text: "Text 3D Flip", as: :h2, rotate_direction: :top, stagger_from: "center") %>
    class Component < Poetry::Core::Component
      helper :magicui_text_3d_flip

      TAGS = %i[div h1 h2 h3 h4 h5 h6 li p span].freeze
      DIRECTIONS = %i[top right bottom left].freeze
      STAGGER_FROM = %w[first last center random].freeze

      AGENT_RULES = [
        "text: is the real text, rendered by the server and read whole by screen readers; the flip is decoration.",
        "text_class: styles the letters at rest and flip_text_class: the face the turn brings round; give them " \
        "different colours or backgrounds to show the turn."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-text-3d-flip" do
            register
            value :direction, from: :rotate_direction_name
            value :stagger
            value :from, from: :stagger_from_value
            value :stiffness
            value :damping
            action :flip, on: :mouseenter
          end
        end
        on :char do
          controller(:"community--magicui-text-3d-flip") { target :char }
        end
      end

      option :text, :string, required: true, doc: "The text to show and flip."
      option :as, :symbol, default: :p, doc: "The element: div, h1 to h6, li, p or span."
      option :rotate_direction, :symbol, default: :right, doc: "Where each letter turns: top, right, bottom or left."
      option :stagger, :integer, default: 50, doc: "Milliseconds between one letter's start and the next."
      option :stagger_from, :string, default: "first",
             doc: "Where the stagger starts: first, last, center, random, or a letter's index."
      option :stiffness, :float, default: 300, doc: "The spring's stiffness."
      option :damping, :float, default: 30, doc: "The spring's damping."
      option :text_class, :string, doc: "Classes for the letters at rest."
      option :flip_text_class, :string, doc: "Classes for the face each turn brings round."

      validates :as, inclusion: { in: TAGS }
      validates :rotate_direction, inclusion: { in: DIRECTIONS }

      part "magicui-text3d-flip", "The text element; data-direction names the turn"
      part "magicui-text3d-flip-word", "One word, kept on one line"
      part "magicui-text3d-flip-char", "One letter's box, the element that turns"
      part "magicui-text3d-flip-face", "The letter at rest"
      part "magicui-text3d-flip-back", "The letter on the face the turn brings round"

      # The root carries the direction, which the item's stylesheet keys the
      # box geometry on.
      def root_attributes
        super("data-direction" => rotate_direction.to_s)
      end

      private

      # The words, each split into grapheme clusters, as the original does.
      def words = text.to_s.split(" ").map(&:grapheme_clusters)

      def rotate_direction_name = rotate_direction.to_s

      def stagger_from_value
        value = stagger_from.to_s
        STAGGER_FROM.include?(value) || value.match?(/\A\d+\z/) ? value : "first"
      end

      def face_class = class_names(css(:face), text_class)

      def back_class = class_names(css(:back), flip_text_class)
    end
  end
end
