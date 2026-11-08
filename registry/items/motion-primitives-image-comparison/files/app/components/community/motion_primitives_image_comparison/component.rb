# frozen_string_literal: true

module Community
  module MotionPrimitivesImageComparison
    # Two images in one frame split by a slider: the left image shows to
    # the left of the slider and the right image to its right, each
    # clipped at the slider's position. The server renders the split at
    # position: (50 by default); dragging the frame moves it, or with
    # enable_hover: true the mouse moves it without pressing. The slider
    # is a keyboard slider too (arrows, Page Up/Down, Home, End). spring:
    # moves it on a poetry-motion spring; unset, it follows exactly, as
    # the original's zero-duration default does. The content block is
    # drawn inside the slider, for a handle.
    #
    # Adapted from motion-primitives/image-comparison (MIT, Copyright (c) 2024 ibelick),
    # https://github.com/ibelick/motion-primitives.
    #
    # @example Dark and light, moved by the mouse
    #   <%= motion_primitives_image_comparison(left_src: light_url, left_alt: "Light", right_src: dark_url,
    #                                          right_alt: "Dark", enable_hover: true, class: "rounded-lg border") %>
    # @example Dragged, with a round handle on a spring
    #   <%= motion_primitives_image_comparison(left_src: before, right_src: after, spring: :bouncy) do %>
    #     <span class="absolute top-1/2 left-1/2 size-8 -translate-1/2 rounded-full bg-background"></span>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_image_comparison

      SPRINGS = %i[gentle snappy bouncy].freeze

      AGENT_RULES = [
        "left_src: shows left of the slider, right_src: right of it; give each an alt: that says what it shows.",
        "The frame has no height of its own beyond its aspect-[16/10] default: pass class: with an aspect or a height to change it.",
        "slider_class: styles the slider line; the content block is drawn inside it, for a handle."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-image-comparison" do
            register
            value :position, from: :start_position
            value :hover, from: :enable_hover
            value :spring, from: :spring_token
            action :start, on: :pointerdown
            action :move, on: :pointermove
            action :stop, on: :pointerup
            action :stop, on: :pointercancel
            action :stop, on: :pointerleave
          end
        end
        on :slider do
          controller :"community--motion-primitives-image-comparison" do
            target :slider
            action :key, on: :keydown
          end
        end
      end

      option :left_src, :string, required: true, doc: "The image shown left of the slider."
      option :left_alt, :string, default: "", doc: "The left image's alt text."
      option :right_src, :string, required: true, doc: "The image shown right of the slider."
      option :right_alt, :string, default: "", doc: "The right image's alt text."
      option :position, :float, default: 50, doc: "Where the slider starts, 0 to 100 percent from the left."
      option :enable_hover, :boolean, default: false, doc: "Moves the slider with the mouse, without pressing."
      option :spring, :symbol, doc: "Moves the slider on a spring (gentle, snappy or bouncy); unset follows exactly."
      option :slider_class, :string, doc: "Classes for the slider line, such as w-0.5 bg-background/30 backdrop-blur-xs."
      option :label, :string, doc: "The slider's accessible name; defaults to Image comparison."

      validates :spring, inclusion: { in: SPRINGS }, allow_nil: true

      part "motion-primitives-image-comparison", "The frame holding both images and the slider",
           states: { "data-hover" => "the mouse moves the slider without pressing" },
           vars: { "--image-comparison-position" => "the slider's position, a percentage from the left" }
      part "motion-primitives-image-comparison-left", "The image left of the slider"
      part "motion-primitives-image-comparison-right", "The image right of the slider"
      part "motion-primitives-image-comparison-slider", "The slider line, a keyboard slider, holding the content block"

      def start_position = position.to_f.clamp(0, 100).round(2)

      def spring_token = spring.to_s

      def slider_label = label.presence || t("community.motion_primitives_image_comparison.label", default: "Image comparison")

      def root_attributes
        super("style" => "--image-comparison-position: #{start_position}%", "data-hover" => (enable_hover ? "true" : nil))
      end
    end
  end
end
