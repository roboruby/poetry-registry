# frozen_string_literal: true

module Community
  module MagicuiMorphingText
    # Large bold text that morphs from one phrase to the next: two stacked
    # copies cross-fade through a blur while an SVG threshold filter
    # sharpens the edges so the letters seem to melt into each other. The
    # server renders the first phrase, so the page is right before any
    # script runs; the controller drives the morph. Reduced motion leaves
    # the first phrase as it is.
    #
    # Adapted from Magic UI's morphing-text (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Three phrases
    #   <%= magicui_morphing_text(texts: ["Hello", "Morphing", "Text"]) %>
    class Component < Poetry::Core::Component
      helper :magicui_morphing_text

      AGENT_RULES = [
        "texts: is an array of short phrases; the first is shown by the server and the rest are morphed through in a loop.",
        "Sized by the original's classes (40pt, 6rem on large screens); pass class: to change size or width."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-morphing-text" do
            register
            value :phrases, from: :phrases_json
            value :morph_time
            value :cooldown_time
          end
        end
        on :first do
          controller(:"community--magicui-morphing-text") { target :first }
        end
        on :second do
          controller(:"community--magicui-morphing-text") { target :second }
        end
      end

      option :texts, ActiveModel::Type::Value.new, default: [], doc: "The phrases to morph through, in order."
      option :morph_time, :float, default: 1.5, doc: "Seconds each morph takes."
      option :cooldown_time, :float, default: 0.5, doc: "Seconds each phrase rests before the next morph."

      part "magicui-morphing-text", "The root with the threshold filter"
      part "magicui-morphing-text-first", "The phrase on show"
      part "magicui-morphing-text-second", "The phrase morphing in"
      part "magicui-morphing-text-filters", "The zero-size SVG holding the threshold filter"

      private

      def phrases = Array(texts).map(&:to_s)

      def phrases_json = phrases.to_json

      def filter_id = @filter_id ||= "#{poetry_instance_id("magicui-morphing-text")}-threshold"

      def first_phrase = phrases.first.to_s

      def second_phrase = (phrases[1] || phrases.first).to_s
    end
  end
end
