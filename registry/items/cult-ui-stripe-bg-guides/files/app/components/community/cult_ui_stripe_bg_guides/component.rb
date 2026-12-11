# frozen_string_literal: true

module Community
  module CultUiStripeBgGuides
    # Vertical guide lines for a page or a box, each a dashed (or solid)
    # 1 px line down its column, with a soft glow that travels along it.
    # The lines and the glows are plain elements: the glow runs on CSS
    # keyframes, a Stimulus controller deals which columns glow, a few at
    # a time, on a timer while the box is on screen and the tab is visible.
    # Contained, the guides fill the component's own box (give it a height
    # with class:) with the block's content above them; by default they
    # are pinned to the viewport behind the page.
    #
    # Adapted from cult-ui's stripe-bg-guides (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example Guides inside a box, glowing in the primary colour
    #   <%= cult_ui_stripe_bg_guides(column_count: 6, animation_duration: 8, glow_color: "var(--primary)",
    #                                random_interval: 3000, contained: true, class: "h-[400px] rounded-lg border") do %>
    #     <h3 class="p-12 text-2xl font-bold">Guides</h3>
    #   <% end %>
    # @example Columns that fit the width, with the second and fourth lines solid
    #   <%= cult_ui_stripe_bg_guides(responsive: true, min_column_width: "6rem", solid_lines: [ 2, 4 ],
    #                                direction: :top_to_bottom, easing: :linear, contained: true, class: "h-96") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_stripe_bg_guides

      DIRECTIONS = %i[top_to_bottom bottom_to_top both random].freeze
      EASINGS = %i[linear ease_in ease_out ease_in_out spring].freeze

      AGENT_RULES = [
        "Give it contained: true and a height with class: (h-[400px]) to keep the guides in their own box, with " \
        "the block's content above them. The default pins them to the viewport behind the whole page.",
        "glow_color: takes any CSS colour, theme tokens such as var(--primary) included (the default is " \
        "var(--accent)); the lines keep the original's colours, light unless dark_mode: true.",
        "Which columns glow is dealt in order, max_active_columns: at a time, every random_interval: " \
        "milliseconds; under reduced motion nothing moves."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-stripe-bg-guides" do
            register
            value :column_count
            value :solid_lines, from: :solid_lines_json
            value :animated
            value :animation_duration
            value :animation_delay
            value :glow_color
            value :glow_size
            value :glow_opacity
            value :randomize
            value :random_interval
            value :direction
            value :easing
            value :responsive
            value :min_column_width
            value :max_active_columns
            value :dark_mode
            value :contained
          end
        end
        on :grid do
          controller(:"community--cult-ui-stripe-bg-guides") { target :grid }
        end
      end

      option :column_count, :integer, default: 4, doc: "How many columns, so how many lines."
      option :solid_lines, ActiveModel::Type::Value.new, default: [],
                                                         doc: "Which lines are solid instead of dashed, counted from 1."
      option :animated, :boolean, default: true, doc: "Lets a glow travel along each active line."
      option :animation_duration, :float, default: 62.0, doc: "Seconds for a glow to cross its line."
      option :animation_delay, :float, default: 0.8, doc: "Seconds each column waits after the one before it."
      option :glow_color, :string, default: "var(--accent)", doc: "The glow's colour: any CSS colour, a theme token included."
      option :glow_size, :string, default: "10vh", doc: "The glow's length, any CSS length."
      option :glow_opacity, :float, default: 0.4, doc: "The glow's opacity, 0 to 1."
      option :randomize, :boolean, default: true,
                         doc: "Moves the glow from some columns to others every random_interval: milliseconds."
      option :random_interval, :integer, default: 9000, doc: "Milliseconds between one dealing of the columns and the next."
      option :direction, :symbol, default: :both,
                                  doc: "top_to_bottom, bottom_to_top, both (starts below, then runs down) or random " \
                                       "(top to bottom in the odd columns, bottom to top in the even)."
      option :easing, :symbol, default: :spring, doc: "linear, ease_in, ease_out, ease_in_out or spring (overshoots)."
      option :responsive, :boolean, default: false, doc: "Draws as many columns as fit min_column_width: wide."
      option :min_column_width, :string, default: "4rem", doc: "The narrowest a column may be when responsive: is on."
      option :max_active_columns, :integer, default: 3, doc: "How many columns glow at once when randomize: is on."
      option :dark_mode, :boolean, default: false, doc: "Draws the darker lines and a dark tail on the glow."
      option :contained, :boolean, default: false,
                         doc: "Keeps the guides inside the component's box instead of pinning them to the viewport."

      validate :known_values

      part "cult-ui-stripe-bg-guides", "The positioned box the guides fill"
      part "cult-ui-stripe-bg-guides-layer", "The decorative layer: in the box when contained, else fixed to the viewport"
      part "cult-ui-stripe-bg-guides-grid", "The grid of columns, padded in from the layer's edges"
      part "cult-ui-stripe-bg-guides-column", "One column; data-active says whether its glow runs"
      part "cult-ui-stripe-bg-guides-line", "The 1 px line, dashed or solid, clipping its glow"
      part "cult-ui-stripe-bg-guides-glow", "The glow strip that travels along the line"
      part "cult-ui-stripe-bg-guides-content", "The content above the guides"

      def call
        element_tag(:div, **root_attributes) do
          safe_join([ layer, (element_tag(:div, content, **element_attributes(:content)) if content?) ].compact)
        end
      end

      def solid_lines_json = list.to_json

      private

      def layer
        element_tag(:div, **element_attributes(:layer, { "aria-hidden" => "true", "data-contained" => contained.to_s,
                                                                  "data-dark" => dark_mode.to_s })) do
          element_tag(:div, **element_attributes(:grid, { "data-responsive" => responsive.to_s })) do
            safe_join(Array.new([ column_count.to_i, 1 ].max) { |index| column(index) })
          end
        end
      end

      def column(index)
        element_tag(:div, **element_attributes(:column, { "data-active" => "true" })) do
          element_tag(:div, **element_attributes(:line, { "data-edge" => edge(index),
                                                          "data-solid" => list.include?(index + 1).to_s })) do
            element_tag(:div, "", **element_attributes(:glow, { "data-direction" => glow_direction(index),
                                                                "hidden" => (true unless animated) }))
          end
        end
      end

      def edge(index)
        return "start" if index.zero?

        index == column_count.to_i - 1 ? "end" : "middle"
      end

      def glow_direction(index)
        case direction.to_s.to_sym
        when :top_to_bottom then "down"
        when :bottom_to_top then "up"
        when :random then index.even? ? "down" : "up"
        else "both"
        end
      end

      def list = Array(solid_lines).map(&:to_i)

      def known_values
        errors.add(:column_count, "must be above 0") unless column_count.to_i.positive?
        errors.add(:max_active_columns, "must not be below 0") if max_active_columns.to_i.negative?
        errors.add(:random_interval, "must be above 0") unless random_interval.to_i.positive?
        errors.add(:animation_duration, "must be above 0") unless animation_duration.to_f.positive?
        errors.add(:glow_opacity, "runs from 0 to 1") unless (0..1).cover?(glow_opacity.to_f)
        errors.add(:direction, "#{direction.inspect} is not one of #{DIRECTIONS.join(", ")}") unless
          DIRECTIONS.include?(direction.to_s.to_sym)
        errors.add(:easing, "#{easing.inspect} is not one of #{EASINGS.join(", ")}") unless
          EASINGS.include?(easing.to_s.to_sym)
        { glow_color: glow_color, glow_size: glow_size, min_column_width: min_column_width }.each do |name, text|
          errors.add(name, "is blank") if text.to_s.strip.empty?
        end
      end
    end
  end
end
