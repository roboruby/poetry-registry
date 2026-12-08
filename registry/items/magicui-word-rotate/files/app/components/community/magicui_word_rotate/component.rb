# frozen_string_literal: true

module Community
  module MagicuiWordRotate
    # A heading whose word turns over into the next in place. The words are
    # server-rendered and stacked in one cell by poetry_word_rotate, so the
    # first shows before any script runs and the line never reflows.
    #
    # Adapted from magicui/word-rotate (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original swaps its h1
    # word by word, the old one leaving before the new one comes in; this
    # composes poetry-motion's word rotate turning down, which marks the
    # word leaving (data-ending-style) and moves the words with CSS, and the
    # item's stylesheet gives the turn the original's drop: out 50 px
    # downward, then in from 50 px above, a quarter second each.
    # motion_props:, the original's motionProps, changes the turn for one
    # heading: where a word waits (initial:), where it rests (animate:) and
    # where it leaves to (exit:), each by opacity, x, y, scale, rotate and
    # filter, and the transition's duration, ease and delay. They ride on
    # the wrapper as custom properties the item's stylesheet reads.
    #
    # @example
    #   <%= magicui_word_rotate(words: %w[Word Rotate], class: "text-4xl font-bold") %>
    # @example Sideways and slower
    #   <%= magicui_word_rotate(words: %w[Build Ship], motion_props: {
    #         initial: { opacity: 0, x: -40 }, animate: { opacity: 1, x: 0 }, exit: { opacity: 0, x: 40 },
    #         transition: { duration: 0.4, ease: "easeInOut" }
    #       }) %>
    class Component < Poetry::Core::Component
      helper :magicui_word_rotate

      AGENT_RULES = [
        "The first word is what renders and what a screen reader hears; order the words so the page reads right with only it.",
        "It rotates forever, so use it as decoration on a heading, never for content a reader must catch.",
        "motion_props: takes initial:, animate:, exit: (opacity:, x:, y:, scale:, rotate:, filter:) and transition: " \
        "(duration: and delay: in seconds, ease:), as the original's motionProps; numbers for x: and y: are pixels, for rotate: degrees."
      ].freeze

      STATES = %i[initial animate exit].freeze
      PROPERTIES = %i[opacity x y scale rotate filter].freeze
      TIMING = %i[duration ease delay].freeze
      # The original's named eases as CSS curves.
      EASES = {
        "linear" => "linear",
        "easeIn" => "cubic-bezier(0.42, 0, 1, 1)",
        "easeOut" => "cubic-bezier(0, 0, 0.58, 1)",
        "easeInOut" => "cubic-bezier(0.42, 0, 0.58, 1)",
        "backIn" => "cubic-bezier(0.31, 0.01, 0.67, -0.53)",
        "backOut" => "cubic-bezier(0.33, 1.53, 0.69, 0.99)"
      }.freeze
      CSS_EASE = /\A(ease|ease-in|ease-out|ease-in-out|linear|step-start|step-end|(cubic-bezier|linear|steps)\([^;]*\))\z/

      option :words, :list, required: true, doc: "The words, the first one first (at least two)."
      option :duration, :integer, default: 2500, doc: "Milliseconds each word shows."
      option :heading_class, :string, default: "", doc: "Classes for the heading, e.g. its size and weight."
      option :motion_props, ActiveModel::Type::Value.new,
             default: {}.freeze,
             doc: "The original's motionProps: { initial:, animate:, exit:, transition: }. A state given no value for a " \
                  "property rests at no offset, full size and opacity 1; without motion_props: the turn is the original's."

      part "magicui-word-rotate", "The clipped wrapper; motion_props: rides here as custom properties",
           vars: { "--magicui-word-rotate-initial-*" => "where a word waits: -opacity, -translate, -scale, -rotate, -filter " \
                                                         "(the original's: faded, 50 px above)",
                   "--magicui-word-rotate-animate-*" => "where the word showing rests (the original's: in place)",
                   "--magicui-word-rotate-exit-*" => "where the word leaving goes (the original's: faded, 50 px below)",
                   "--magicui-word-rotate-duration" => "each half of the turn (0.25s)",
                   "--magicui-word-rotate-ease" => "its curve (ease-out)",
                   "--magicui-word-rotate-delay" => "the wait before each half (0s)" }
      part "magicui-word-rotate-heading", "The heading holding the rotating word"

      def before_render
        raise ArgumentError, "magicui_word_rotate motion_props: takes a Hash" unless motion_props.is_a?(Hash)

        props = motion_props.to_h.symbolize_keys
        unknown = props.keys - STATES - [ :transition ]
        STATES.each { |state| unknown += (props[state].to_h.symbolize_keys.keys - PROPERTIES).map { :"#{state}.#{it}" } }
        unknown += (props[:transition].to_h.symbolize_keys.keys - TIMING).map { :"transition.#{it}" }
        return if unknown.empty?

        raise ArgumentError, "magicui_word_rotate motion_props: reads #{STATES.join(", ")} (#{PROPERTIES.join(", ")}) " \
                             "and transition (#{TIMING.join(", ")}); got #{unknown.join(", ")}"
      end

      # The wrapper, with motion_props: as the custom properties the item's
      # stylesheet reads. Without it nothing is written and the
      # stylesheet's own values, the original's turn, stand.
      def root_attributes
        vars = motion_vars
        super(vars.empty? ? {} : { "style" => vars.map { |name, value| "#{name}: #{value}" }.join("; ") })
      end

      def rotating_words
        render Poetry::Motion::WordRotate::Component.new(words: words, interval: duration, rounds: 0, direction: :down)
      end

      private

      # Each state's look, a property the state leaves out resting in place
      # (as the original's heading rests), and the transition's
      # timing where the props give it.
      def motion_vars
        props = motion_props.to_h.symbolize_keys
        return {} if props.empty?

        vars = STATES.each_with_object({}) do |state, out|
          look = props[state].to_h.symbolize_keys
          prefix = "--magicui-word-rotate-#{state}"
          out["#{prefix}-opacity"] = look.fetch(:opacity, 1)
          out["#{prefix}-translate"] = "#{length(look[:x], "px")} #{length(look[:y], "px")}"
          out["#{prefix}-scale"] = look.fetch(:scale, 1)
          out["#{prefix}-rotate"] = length(look[:rotate], "deg")
          out["#{prefix}-filter"] = look.fetch(:filter, "none")
        end
        timing = props[:transition].to_h.symbolize_keys
        vars["--magicui-word-rotate-duration"] = "#{timing[:duration]}s" if timing.key?(:duration)
        vars["--magicui-word-rotate-delay"] = "#{timing[:delay]}s" if timing.key?(:delay)
        vars["--magicui-word-rotate-ease"] = ease(timing[:ease]) if timing.key?(:ease)
        vars
      end

      # A number in the given unit; a string is already CSS.
      def length(value, unit)
        case value
        when nil then "0#{unit}"
        when Numeric then "#{value}#{unit}"
        else value.to_s
        end
      end

      # The original's ease: one of its names, four numbers for a cubic
      # bezier, or a CSS timing function as it is.
      def ease(value)
        return "cubic-bezier(#{value.join(", ")})" if value.is_a?(Array) && value.size == 4 && value.all?(Numeric)
        return EASES[value.to_s] if EASES.key?(value.to_s)
        return value.to_s if value.to_s.match?(CSS_EASE)

        raise ArgumentError, "magicui_word_rotate motion_props: transition ease: takes #{EASES.keys.join(", ")}, " \
                             "[x1, y1, x2, y2] or a CSS timing function (got #{value.inspect})"
      end
    end
  end
end
