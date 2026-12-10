# frozen_string_literal: true

module Community
  module CultUiAiBlobWarp
    # A round avatar for an AI: a small circular frame, bordered and filled
    # with the muted colour, in which a WebGL2 shader swirls a palette into
    # slowly warping checks (or stripes, or an edge). The frame breathes,
    # a little larger and turned, on a CSS loop. The shader draws on a
    # canvas that a Stimulus controller runs: it pauses off screen and in a
    # hidden tab, draws one still frame under reduced motion (where the
    # breathing stops too), and takes a new speed at any time from its
    # speed value. Under the canvas, and wherever WebGL2 is missing, a
    # linear gradient of the same colours fills the frame. With a label it
    # is an image of that name; without one it is decoration.
    #
    # Adapted from cult-ui's ai-blob-warp (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Its shader
    # is Paper's Warp, from @paper-design/shaders 0.0.81 (Apache-2.0,
    # Copyright 2026 Paper), https://github.com/paper-design/shaders. The
    # original's warpProps are this component's own options.
    #
    # @example An assistant's avatar beside its reply
    #   <%= cult_ui_ai_blob_warp(label: "Assistant") %>
    # @example Larger, warm and faster
    #   <%= cult_ui_ai_blob_warp(label: "Assistant", class: "size-14",
    #                            colors: %w[#fda4af #fb923c #f472b6 #fecdd3], speed: 2) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_ai_blob_warp

      # The original's four stops: pink, violet, cyan, blue.
      DEFAULT_COLORS = %w[#ff0080 #7928ca #00d4ff #0070f3].freeze
      SHAPES = %i[checks stripes edge].freeze
      # The most colours the shader mixes.
      MAX_COLORS = 10
      # The original's breath, in seconds.
      PULSE_DURATION = 5.2
      # A colour is a CSS colour or a var() of one: words, digits, #, and
      # the punctuation of a colour function.
      COLOR = %r{\A[#\w\s().,%+\-/]+\z}

      AGENT_RULES = [
        "A decorative or labelled AI avatar: pass label: when it names the assistant, leave it out beside a name " \
        "already written. It is size-8; class: sets another size (size-14).",
        "colors: takes one to ten CSS colours (the original's four by default; var(--chart-1) and its like follow " \
        "the theme). speed: is 1 by default and 0 holds the shader still; a script changes it at runtime by writing " \
        "the root's data-community--cult-ui-ai-blob-warp-speed-value.",
        "pulse_duration: sets the breathing loop in seconds; a class can set it instead: " \
        "[--community-cult-ui-ai-blob-warp-pulse:1.65s]."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-ai-blob-warp" do
            register
            value :colors, from: :colors_json
            value :speed
            value :params, from: :params_json
          end
        end
        on :canvas do
          controller(:"community--cult-ui-ai-blob-warp") { target :canvas }
        end
      end

      option :colors, ActiveModel::Type::Value.new, default: DEFAULT_COLORS,
                                                    doc: "The palette, one to ten CSS colours in the order the shader mixes them."
      option :speed, :float, default: 1.0, doc: "How fast the shader moves: 1 is the original's, 0 holds it still, below 0 runs it back."
      option :distortion, :float, default: 0.25, doc: "How far the value noise pushes the pattern, 0 to 1."
      option :swirl, :float, default: 0.8, doc: "How strongly the pattern swirls, 0 to 1."
      option :swirl_iterations, :integer, default: 10, doc: "How many swirls fold into one another, 0 to 20."
      option :shape, :symbol, default: :checks, doc: "The pattern the colours follow: checks, stripes or edge."
      option :shape_scale, :float, default: 1.0, doc: "The size of the pattern's shapes, 0 to 1."
      option :softness, :float, default: 1.0, doc: "How softly one colour blends into the next: 0 is a hard edge, 1 a smooth one."
      option :proportion, :float, default: 0.54, doc: "The balance between the colours, 0 to 1."
      option :scale, :float, default: 0.2, doc: "The zoom of the whole pattern: smaller shows more of it."
      option :pulse_duration, :float, default: PULSE_DURATION, doc: "Seconds for one breath of the frame, larger and turned and back."
      option :label, :string, doc: "The avatar's name for assistive technology; without one it is decorative and hidden."

      validate :known_values

      part "cult-ui-ai-blob-warp", "The round frame: border and muted fill, sized by class:; role=img when labelled"
      part "cult-ui-ai-blob-warp-pulse", "The breathing layer: the palette's gradient, which the canvas covers once it draws"
      part "cult-ui-ai-blob-warp-canvas", "The canvas the shader draws on"

      # The root: an image of the label's name, or decoration, carrying the
      # palette and the breath as custom properties when they are not the
      # original's (the item's stylesheet reads them).
      def root_attributes
        named = label.present? ? { "role" => "img", "aria-label" => label } : { "aria-hidden" => "true" }
        super(named.merge("style" => custom_properties))
      end

      private

      def palette = Array(colors).map { _1.to_s.strip }

      def colors_json = palette.to_json

      # The shader's parameters, keyed by its uniforms' names.
      def params_json
        { distortion: distortion, swirl: swirl, swirlIterations: swirl_iterations, shape: shape.to_s,
          shapeScale: shape_scale, softness: softness, proportion: proportion, scale: scale }.to_json
      end

      # The fallback gradient's stops (a single colour twice, as a gradient
      # needs two) and the breath, only where they differ from the original's.
      def custom_properties
        properties = []
        unless palette == DEFAULT_COLORS
          stops = palette.size == 1 ? palette * 2 : palette
          properties << "--community-cult-ui-ai-blob-warp-colors: #{stops.join(", ")}"
        end
        properties << "--community-cult-ui-ai-blob-warp-pulse: #{pulse_duration.round(3)}s" unless pulse_duration == PULSE_DURATION
        properties.join("; ").presence
      end

      def known_values
        errors.add(:colors, "takes one to #{MAX_COLORS} colours") unless (1..MAX_COLORS).cover?(palette.size)
        bad = palette.reject { _1.match?(COLOR) }
        errors.add(:colors, "#{bad.first.inspect} is not a CSS colour") if bad.any?
        errors.add(:shape, "#{shape.inspect} is not one of #{SHAPES.join(", ")}") unless SHAPES.include?(shape.to_s.to_sym)
        errors.add(:pulse_duration, "must be above 0") unless pulse_duration.to_f.positive?
        errors.add(:swirl_iterations, "runs from 0 to 20") unless (0..20).cover?(swirl_iterations.to_i)
      end
    end
  end
end
