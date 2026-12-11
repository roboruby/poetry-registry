# frozen_string_literal: true

module Community
  module CultUiGridBeam
    # A box divided into a grid by thin lines, with soft glowing beams
    # that travel along the dividers: one beam on each inner row line runs
    # left to right, one on each inner column line runs top to bottom, each
    # at its own speed and offset, and where two beams meet at a crossing
    # a small flare lights up. The beams come from one of four palettes
    # (colorful, mono, ocean, sunset), each with a set for a dark surface
    # and one for a light surface, fade in over 0.8 seconds, swell and
    # ease when they breathe, and fade out over 0.6 seconds when the grid
    # is paused. The content sits above the beams in the component's
    # block; give the box its corners and border with class:, and the
    # canvas follows its corners. A Stimulus controller draws the beams at
    # the box's device pixels, pauses off screen and in a hidden tab, and
    # draws one still frame under reduced motion.
    #
    # Adapted from cult-ui's grid-beam (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A table whose cells line up with the beams
    #   <%= cult_ui_grid_beam(rows: 3, cols: 2, class: "rounded-xl border bg-card/40") do %>
    #     <div class="grid h-full grid-cols-[repeat(2,1fr)] grid-rows-[repeat(3,1fr)]">
    #       <% %w[Name Role Ada Engineer Lin Design].each do |cell| %>
    #         <div class="px-4 py-3 text-sm"><%= cell %></div>
    #       <% end %>
    #     </div>
    #   <% end %>
    # @example Ocean beams that follow the page's scheme, slower and fainter
    #   <%= cult_ui_grid_beam(color_variant: :ocean, theme: :auto, duration: 4.2, strength: 0.85,
    #                         breathe: false, class: "h-64 rounded-xl border") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_grid_beam

      # The original's four palettes.
      COLOR_VARIANTS = %i[colorful mono ocean sunset].freeze
      # Which set of a palette the beams take: the dark surface's, the
      # light surface's, or the one a .dark ancestor calls for.
      THEMES = %i[dark light auto].freeze

      AGENT_RULES = [
        "A decorative grid of beams behind content: lay the block's content out in the same rows: and cols: " \
        "(a CSS grid of equal tracks) so the cells line up with the dividers.",
        "theme: :dark is the original's default; pass theme: :auto on a page that switches schemes, so the " \
        "beams take the light palette unless a .dark ancestor is present.",
        "With an id:, page controls drive it at once: data-cult-ui-grid-beam-for: the id (several ids, " \
        "separated by spaces) and data-cult-ui-grid-beam-option: an option's name, on a poetry_toggle_group, " \
        "poetry_slider, poetry_switch, poetry_select, an input, or a poetry_button (a value: sets the option " \
        "to it, no value flips a true or false option)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-grid-beam" do
            register
            value :rows
            value :cols
            value :color_variant
            value :theme
            value :active
            value :duration
            value :strength
            value :breathe
          end
        end
        on :dividers do
          controller(:"community--cult-ui-grid-beam") { target :dividers }
        end
        on :canvas do
          controller(:"community--cult-ui-grid-beam") { target :canvas }
        end
      end

      option :rows, :integer, default: 3, doc: "How many rows the dividers make (at least 2); a beam runs on each inner line."
      option :cols, :integer, default: 4, doc: "How many columns the dividers make (at least 2)."
      option :color_variant, :symbol, default: :colorful, doc: "The beams' palette: colorful, mono, ocean or sunset."
      option :theme, :symbol, default: :dark,
                              doc: "Which set of the palette the beams take: :dark (the original's default, " \
                                   "brighter beams for a dark surface), :light, or :auto (dark under a .dark " \
                                   "ancestor, light otherwise)."
      option :active, :boolean, default: true,
                               doc: "Whether the beams run; turned off, they fade out over 0.6 seconds."
      option :duration, :float, default: 3.0,
                                doc: "Seconds a row's beam takes to cross the box; a column's takes a fifth longer."
      option :strength, :float, default: 1.0, doc: "Multiplies every beam's and flare's opacity."
      option :breathe, :boolean, default: true, doc: "The beams' length swells and eases on a slow wave."

      validate :known_values

      part "cult-ui-grid-beam", "The positioned box the grid fills; its corners and border come from class:",
           states: { "data-color-variant" => { condition: "the palette the beams take",
                                               values: COLOR_VARIANTS.map(&:to_s) } }
      part "cult-ui-grid-beam-layer", "The decorative layer over the whole box: dividers and canvas"
      part "cult-ui-grid-beam-dividers", "The SVG of the grid's inner lines, in the theme's border colour"
      part "cult-ui-grid-beam-canvas", "The canvas the beams and flares are drawn on, over the dividers"
      part "cult-ui-grid-beam-content", "The content above the beams"

      def call
        element_tag(:div, **root_attributes) do
          safe_join([ layer, (element_tag(:div, content, **element_attributes(:content)) if content?) ].compact)
        end
      end

      # The root's attributes: the palette it draws, for content that
      # follows it.
      def root_attributes
        super("data-color-variant" => color_variant.to_s)
      end

      private

      def layer
        element_tag(:div, **element_attributes(:layer, { "aria-hidden" => "true" })) do
          safe_join([ dividers, element_tag(:canvas, "", **element_attributes(:canvas)) ])
        end
      end

      # A line across the box at each inner row, and down it at each inner
      # column, placed in percentages so they stretch with the box.
      def dividers
        element_tag(:svg, **element_attributes(:dividers, { "preserveAspectRatio" => "none" })) do
          across = (1...grid_rows).map { |row| line("0", "100%", percent(row, grid_rows), percent(row, grid_rows)) }
          down = (1...grid_cols).map { |col| line(percent(col, grid_cols), percent(col, grid_cols), "0", "100%") }
          safe_join(across + down)
        end
      end

      def line(x1, x2, y1, y2) = tag.line(x1: x1, x2: x2, y1: y1, y2: y2, "stroke-width": "1")

      def percent(index, count) = "#{format("%g", (index * 100.0 / count).round(4))}%"

      def grid_rows = [ rows.to_i, 2 ].max

      def grid_cols = [ cols.to_i, 2 ].max

      def known_values
        errors.add(:color_variant, "#{color_variant.inspect} is not one of #{COLOR_VARIANTS.join(", ")}") unless
          COLOR_VARIANTS.include?(color_variant.to_s.to_sym)
        errors.add(:theme, "#{theme.inspect} is not one of #{THEMES.join(", ")}") unless THEMES.include?(theme.to_s.to_sym)
        errors.add(:duration, "must be above 0") unless duration.to_f.positive?
      end
    end
  end
end
