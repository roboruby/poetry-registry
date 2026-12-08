# frozen_string_literal: true

module Community
  module MotionPrimitivesTextEffect
    # Text that enters piece by piece: split by word (the default),
    # character or line, each piece fades, blurs, scales or slides in a
    # step after the one before it. The server renders the finished text;
    # the motion is one CSS keyframe per piece from the preset's hidden
    # look to the piece's own style, played on load with no JavaScript and
    # held still under reduced motion. With trigger: false it renders
    # hidden, ready to enter; when trigger: turns false later (a Turbo
    # morph, or a button's command) a small controller plays the way out,
    # the pieces leaving last first, and hides it.
    #
    # Adapted from motion-primitives/text-effect (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives. The presets
    # keep its values (12 px blur, 20 px of travel, scale from 0), its
    # 0.3 s per piece divided by speed_segment, and its stagger (0.03 s a
    # character, 0.05 s a word, 0.1 s a line) divided by speed_reveal.
    # variants:, container_transition: and segment_transition: take the
    # original's own: the server merges them as the original does and
    # the controller plays the result through poetry-motion's engine, in
    # place of the keyframes.
    #
    # @example A heading that blurs in word by word
    #   <%= motion_primitives_text_effect(text: "Animate your ideas", preset: :blur, tag: :h3, class: "text-2xl") %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_text_effect

      TAGS = %i[article div h1 h2 h3 h4 h5 h6 li p section span].freeze
      PERS = %i[word char line].freeze

      # Each preset's hidden look, from the original's item variants.
      PRESETS = {
        fade: {},
        blur: { blur: 12 },
        fade_in_blur: { y: 20, blur: 12 },
        scale: { scale: 0 },
        slide: { y: 20 }
      }.freeze

      # Seconds between one piece and the next, before speed_reveal.
      STAGGER = { char: 0.03, word: 0.05, line: 0.1 }.freeze

      AGENT_RULES = [
        "An entrance for text already on the page: the finished text renders on the server and reads the same without motion.",
        "Split by line only for text: with newlines in it; each line becomes one block.",
        "trigger: false renders it hidden. Flipping trigger: through a Turbo morph, or a button with commandfor: its id and " \
        "command: \"--toggle\", \"--show\" or \"--hide\", plays the way out and the entrance.",
        "variants: { container:, item: } (each hidden:, visible:, exit:), container_transition: and segment_transition: " \
        "take the original's motion values; any of them hands the motion to the controller."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-text-effect" do
            register
            value :shown, from: :trigger
            value :variants, from: :variants_json, if: -> { engine? }
            action :command, on: :command
          end
        end
      end

      option :text, :string, doc: "The text to animate, a plain string."
      option :per, :symbol, default: :word, doc: "How to split it: word, char or line."
      option :tag, :symbol, default: :p, doc: "The element: article, div, h1 to h6, li, p, section or span."
      option :preset, :symbol, default: :fade, doc: "The look pieces start from: fade, blur, fade_in_blur, scale or slide."
      option :delay, :float, default: 0.0, doc: "Seconds before the first piece starts."
      option :speed_reveal, :float, default: 1.0, doc: "Divides the step between pieces; higher reveals faster."
      option :speed_segment, :float, default: 1.0, doc: "Divides each piece's 0.3 s; higher moves each piece faster."
      option :segment_wrapper_class, :string, doc: "Wraps every segment in a span with these classes."
      option :trigger, :boolean, default: true, doc: "Whether the text shows; false renders it hidden, and a later change plays the way out or in."
      option :variants, ActiveModel::Type::Value.new,
             doc: "The original's variants, { container: { hidden:, visible:, exit: }, item: { hidden:, visible:, exit: } }, " \
                  "in its keys (opacity, x, y, scale, rotateX, filter; a transition: in visible). Replaces the preset's."
      option :container_transition, ActiveModel::Type::Value.new,
             doc: "Merged into the container's visible transition, e.g. { staggerChildren: 0.1, delayChildren: 0.2 }."
      option :segment_transition, ActiveModel::Type::Value.new,
             doc: "Merged into each piece's transition, e.g. { type: \"spring\", bounce: 0.3 } or { duration: 0.6, ease: \"easeOut\" }."

      validates :text, presence: true
      validates :per, inclusion: { in: PERS }
      validates :tag, inclusion: { in: TAGS }
      validates :preset, inclusion: { in: PRESETS.keys }
      validates :delay, numericality: { greater_than_or_equal_to: 0 }
      validates :speed_reveal, :speed_segment, numericality: { greater_than: 0 }
      validate :motion_shape

      part "motion-primitives-text-effect", "The text element; class: and other attributes land here",
           states: { "data-state" => { condition: "always", values: %w[shown leaving hidden] },
                     "data-variants" => "the controller plays the motion (variants: or a transition given)" },
           vars: { "--motion-primitives-text-effect-y" => "the pieces' starting vertical offset",
                   "--motion-primitives-text-effect-scale" => "the pieces' starting scale",
                   "--motion-primitives-text-effect-blur" => "the pieces' starting blur",
                   "--motion-primitives-text-effect-duration" => "how long each piece takes" }
      part "motion-primitives-text-effect-segment", "One animated piece: a line, a word, a space or a character",
           vars: { "--motion-primitives-text-effect-at" => "when this piece starts",
                   "--motion-primitives-text-effect-out" => "when this piece leaves" }
      part "motion-primitives-text-effect-wrapper", "A word (per: :char) or segment_wrapper_class span around a segment"

      # @api private
      def call
        @index = 0
        @pieces = per == :char ? segments.sum { _1.chars.size } : segments.size
        body = safe_join(segments.map { |segment| segment_markup(segment) })
        body = safe_join([ element_tag(:span, text, class: "sr-only"), body ]) unless per == :line
        state = { "style" => motion_style, "data-state" => trigger ? "shown" : "hidden", "hidden" => (trigger ? nil : ""),
                  "data-variants" => (engine? ? "" : nil) }
        element_tag(tag, body, **root_attributes(state.compact))
      end

      private

      def segments
        per == :line ? text.split("\n") : text.split(/(\s+)/)
      end

      def segment_markup(segment)
        content =
          if per == :char
            chars = safe_join(segment.chars.map { |char| piece(char, :segment, hidden: true) })
            element_tag(:span, chars, **element_attributes(:wrapper, { "class" => css(:word) }))
          else
            piece(segment, per == :line ? :line : :segment, hidden: per == :word)
          end
        return content if segment_wrapper_class.blank?

        wrapper = [ per == :line ? "block" : "inline-block", segment_wrapper_class ].join(" ")
        element_tag(:span, content, **element_attributes(:wrapper, { "class" => wrapper }))
      end

      def piece(value, style, hidden:)
        step = STAGGER.fetch(per) / speed_reveal
        at = delay + (@index * step)
        out = delay + ((@pieces - 1 - @index) * step)
        @index += 1
        element_tag(:span, value, **element_attributes(:segment, {
          "class" => css(style),
          "style" => "--motion-primitives-text-effect-at: #{seconds(at)}; --motion-primitives-text-effect-out: #{seconds(out)}",
          "aria-hidden" => hidden ? "true" : nil
        }.compact))
      end

      def motion_style
        look = PRESETS.fetch(preset, {})
        {
          y: "#{look.fetch(:y, 0)}px", scale: look.fetch(:scale, 1), blur: "#{look.fetch(:blur, 0)}px",
          duration: seconds(0.3 / speed_segment)
        }.map { |name, value| "--motion-primitives-text-effect-#{name}: #{value}" }.join("; ")
      end

      def seconds(value) = "#{format('%g', value.to_f.round(3) + 0.0)}s"

      # The original's default container: it fades in and staggers its pieces.
      CONTAINER = {
        "hidden" => { "opacity" => 0 },
        "visible" => { "opacity" => 1, "transition" => { "staggerChildren" => 0.05 } },
        "exit" => { "transition" => { "staggerChildren" => 0.05, "staggerDirection" => -1 } }
      }.freeze

      def engine? = [ variants, container_transition, segment_transition ].any?(&:present?)

      # The variants the controller plays, merged as the original merges
      # them: its stagger (or the container's own staggerChildren) and delay
      # go under container_transition:, and each piece's 0.3 s over
      # speed_segment under segment_transition:, in visible and exit alike.
      def variants_json
        given = camelized(variants || {})
        timing = given.dig("container", "visible", "transition") || {}
        stagger = timing.fetch("staggerChildren", STAGGER.fetch(per) / speed_reveal)
        container = with_transition(given["container"] || CONTAINER,
                                     { "staggerChildren" => stagger, "delayChildren" => timing.fetch("delayChildren", delay) }
                                       .merge(camelized(container_transition || {})))
        item = with_transition(given["item"] || preset_item,
                               { "duration" => 0.3 / speed_segment }.merge(camelized(segment_transition || {})))
        { "container" => container, "item" => item }.to_json
      end

      def with_transition(base, transition)
        main = transition.except("exit")
        base.merge(
          "visible" => (base["visible"] || {}).merge("transition" => (base.dig("visible", "transition") || {}).merge(main)),
          "exit" => (base["exit"] || {}).merge("transition" => (base.dig("exit", "transition") || {}).merge(main, "staggerDirection" => -1))
        )
      end

      # The preset as the original's item variants.
      def preset_item
        look = PRESETS.fetch(preset, {})
        hidden = { "opacity" => 0 }
        visible = { "opacity" => 1 }
        hidden["y"], visible["y"] = look[:y], 0 if look[:y]
        hidden["scale"], visible["scale"] = look[:scale], 1 if look[:scale]
        hidden["filter"], visible["filter"] = "blur(#{look[:blur]}px)", "blur(0px)" if look[:blur]
        { "hidden" => hidden, "visible" => visible, "exit" => hidden }
      end

      # The original's keys, given in either case: rotate_x is rotateX.
      def camelized(value)
        case value
        when Hash then value.to_h { |key, inner| [ key.to_s.camelize(:lower), camelized(inner) ] }
        when Array then value.map { camelized(_1) }
        else value
        end
      end

      def motion_shape
        unless variants.nil? || (variants.is_a?(Hash) && variants.all? { |key, value| %w[container item].include?(key.to_s) && value.is_a?(Hash) })
          errors.add(:variants, "must be a hash of container: and item:, each a hash of hidden:, visible: and exit:")
        end
        errors.add(:container_transition, "must be a hash") unless container_transition.nil? || container_transition.is_a?(Hash)
        errors.add(:segment_transition, "must be a hash") unless segment_transition.nil? || segment_transition.is_a?(Hash)
      end
    end
  end
end
