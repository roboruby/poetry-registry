# frozen_string_literal: true

module Community
  module CultUiFlutedGlass
    # An image seen through fluted glass: a WebGL2 shader slices the
    # picture into ribs, bends each one like a prism, a lens or a fold,
    # and shades its edges with a shadow and a highlight tint, with blur,
    # stretch, a frame margin and grain to taste. The box fills its width
    # at 16:9 unless class: sizes it, and the image fits it by fit:.
    #
    # The server renders the image itself, a plain <img>, which is what
    # shows before the shader's texture loads and wherever WebGL2 is
    # missing. A Stimulus controller draws the shader on a canvas over
    # it, once when the texture loads and again on a resize or a change
    # to any value, since the glass stands still. With an id:, controls
    # on the page tune it as they move: sliders, selects, text fields, a
    # toggle group of images, a form whose field loads an address, and
    # buttons that apply a set of options or put back the page's own.
    #
    # Adapted from cult-ui's fluted-glass (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Its shader
    # is Paper's Fluted Glass, from @paper-design/shaders 0.0.81 (Apache-2.0,
    # Copyright 2026 Paper), https://github.com/paper-design/shaders,
    # powered by Paper Shaders. The options are the original's defaults
    # over the shader's own; PRESETS are the shader library's four.
    #
    # @example An image behind ribbed glass
    #   <%= cult_ui_fluted_glass(src: image_url("hero.webp"), alt: "The studio at dusk",
    #                            class: "rounded-2xl") %>
    # @example One of the library's presets, as options
    #   <%= cult_ui_fluted_glass(src: image_url("hero.webp"),
    #                            **Community::CultUiFlutedGlass::Component::PRESETS[:folds]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_fluted_glass

      FITS = %i[cover contain none].freeze
      SHAPES = %i[lines lines_irregular wave zigzag pattern].freeze
      DISTORTION_SHAPES = %i[prism lens contour cascade flat].freeze
      # The glass's tints: no background behind the image, black shadows
      # and white highlights.
      COLOR_BACK = "#00000000"
      COLOR_SHADOW = "#000000"
      COLOR_HIGHLIGHT = "#ffffff"

      # The shader library's presets, in its order, as this helper's
      # options. Default is the component's own defaults.
      PRESETS = {
        default: { fit: :cover, scale: 1, color_back: COLOR_BACK, color_shadow: COLOR_SHADOW,
                   color_highlight: COLOR_HIGHLIGHT, shadows: 0.25, size: 0.5, angle: 0, distortion_shape: :prism,
                   highlights: 0.1, shape: :lines, distortion: 0.5, shift: 0, blur: 0, edges: 0.25, stretch: 0,
                   margin: 0, grain_mixer: 0, grain_overlay: 0 },
        abstract: { fit: :cover, scale: 4, color_back: COLOR_BACK, color_shadow: COLOR_SHADOW,
                    color_highlight: COLOR_HIGHLIGHT, shadows: 0, size: 0.7, angle: 30, distortion_shape: :flat,
                    highlights: 0, shape: :lines_irregular, distortion: 1, shift: 0, blur: 1, edges: 0.5, stretch: 1,
                    margin: 0, grain_mixer: 0.1, grain_overlay: 0.1 },
        waves: { fit: :cover, scale: 1.2, color_back: COLOR_BACK, color_shadow: COLOR_SHADOW,
                 color_highlight: COLOR_HIGHLIGHT, shadows: 0, size: 0.9, angle: 0, distortion_shape: :contour,
                 highlights: 0, shape: :wave, distortion: 0.5, shift: 0, blur: 0.1, edges: 0.5, stretch: 1,
                 margin: 0, grain_mixer: 0, grain_overlay: 0.05 },
        folds: { fit: :cover, scale: 1, color_back: COLOR_BACK, color_shadow: COLOR_SHADOW,
                 color_highlight: COLOR_HIGHLIGHT, shadows: 0.4, size: 0.4, angle: 0, distortion_shape: :cascade,
                 highlights: 0, shape: :lines, distortion: 0.75, shift: 0, blur: 0.25, edges: 0.5, stretch: 0,
                 margin: 0.1, grain_mixer: 0, grain_overlay: 0 }
      }.freeze

      AGENT_RULES = [
        "An image behind fluted glass: src: is the image's address (it must answer CORS for the shader to draw " \
        "it; the plain image shows otherwise), alt: describes it or leave it blank for decoration. The box is " \
        "w-full at 16:9; class: sizes it (absolute inset-0 size-full to fill a positioned frame).",
        "The shader's options keep the original's defaults; PRESETS[:default|:abstract|:waves|:folds] are the " \
        "library's presets as options to splat into the helper.",
        "With an id:, page controls tune it at once: data-cult-ui-fluted-glass-for: the id and " \
        "data-cult-ui-fluted-glass-option: an option's name on a poetry_slider, poetry_select, poetry_toggle_group " \
        "or input; a form with the -for attribute applies its option fields when submitted; a button with " \
        "command: \"--set\" applies the JSON options in its value, \"--reset\" puts back the page's own."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-fluted-glass" do
            register
            value :src
            value :fit, from: :fit_name
            value :color_back
            value :color_shadow
            value :color_highlight
            value :size
            value :shadows
            value :highlights
            value :angle
            value :shape, from: :shape_name
            value :distortion_shape, from: :distortion_shape_name
            value :distortion
            value :shift
            value :stretch
            value :blur
            value :edges
            value :margin
            value :grain_mixer
            value :grain_overlay
            value :scale
            action :command, on: :command
          end
        end
        on :image do
          controller(:"community--cult-ui-fluted-glass") { target :image }
        end
        on :canvas do
          controller(:"community--cult-ui-fluted-glass") { target :canvas }
        end
      end

      option :src, :string, required: true, doc: "The image's address; the shader needs it to answer CORS."
      option :alt, :string, default: "", doc: "The image's description; blank when it is decoration."
      option :fit, :symbol, default: :cover,
                            doc: "How the image fits the box: cover fills it, contain shows it whole, none draws " \
                                 "it at the shader's own small size with its edges streaked out."
      option :scale, :float, default: 1.0, doc: "Zooms the image about its centre: 4 shows a quarter of its width."
      option :color_back, :string, default: COLOR_BACK, doc: "The colour behind the image: any CSS colour, transparent by default."
      option :color_shadow, :string, default: COLOR_SHADOW, doc: "The tint of each rib's shadow."
      option :color_highlight, :string, default: COLOR_HIGHLIGHT, doc: "The tint of each rib's highlight."
      option :size, :float, default: 0.5, doc: "The ribs' width, 0 to 1: 0 slices the image into 200, 1 into 5."
      option :shadows, :float, default: 0.25, doc: "How dark the ribs' shadows are, 0 to 1."
      option :highlights, :float, default: 0.1, doc: "How bright the line at each rib's edge is, 0 to 1."
      option :angle, :float, default: 0.0, doc: "The ribs' direction in degrees: 0 upright, 90 lying down."
      option :shape, :symbol, default: :lines,
                              doc: "The ribs' course: lines, lines_irregular, wave, zigzag or pattern."
      option :distortion_shape, :symbol, default: :prism,
                                         doc: "How a rib bends the image: prism, lens, contour, cascade or flat."
      option :distortion, :float, default: 0.5, doc: "How far each rib bends the image, 0 to 1."
      option :shift, :float, default: 0.0, doc: "Slides the image within every rib, -1 to 1."
      option :stretch, :float, default: 0.0, doc: "Stretches the image along each rib's edges, 0 to 1."
      option :blur, :float, default: 0.0, doc: "Blurs the image along the ribs, 0 to 1."
      option :edges, :float, default: 0.25, doc: "How much the image's own edges blur and bend, 0 to 1."
      option :margin, :float, default: 0.0, doc: "A frame of plain image round the glass, 0 to 1 of the box on each side."
      option :grain_mixer, :float, default: 0.0, doc: "Grain that breaks the bending up, 0 to 1."
      option :grain_overlay, :float, default: 0.0, doc: "Grain laid over the whole picture, 0 to 1."

      validate :known_values

      part "cult-ui-fluted-glass", "The box the glass fills: w-full at 16:9 unless class: sizes it; data-drawn once " \
                                   "the shader has drawn"
      part "cult-ui-fluted-glass-image", "The image itself, fitted by fit:: what shows until the shader draws, " \
                                         "and without WebGL2"
      part "cult-ui-fluted-glass-canvas", "The canvas the shader draws on, over the image"

      private

      def fit_name = fit.to_s

      def shape_name = shape.to_s

      def distortion_shape_name = distortion_shape.to_s

      def known_values
        errors.add(:src, "is blank") if src.to_s.strip.empty?
        { fit: [ fit, FITS ], shape: [ shape, SHAPES ], distortion_shape: [ distortion_shape, DISTORTION_SHAPES ] }
          .each do |name, (value, allowed)|
            errors.add(name, "#{value.inspect} is not one of #{allowed.join(", ")}") unless allowed.include?(value.to_s.to_sym)
          end
        errors.add(:scale, "must be above 0") unless scale.to_f.positive?
      end
    end
  end
end
