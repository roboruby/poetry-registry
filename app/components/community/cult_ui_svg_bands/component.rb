# frozen_string_literal: true

module Community
  module CultUiSvgBands
    # A wide section band drawn as an SVG that fills its container's width:
    # 22 named profiles (battlement and zigzag trims, steep hero edges, stepped
    # and chamfered panels, ornamental frames, pyramid steps), or any closed
    # path of your own with its viewBox. Bands are filled with the page's
    # background colour and outlined with a one-unit hairline in the text
    # colour, so one laid over a section blends into it. Each named band keeps
    # the original's viewBox, title and numbers; the castle wall and the
    # zigzag are worked out in Ruby the way the original works them out, and
    # Shapes.castle_wall_band_path and Shapes.zigzag_sawtooth_band_path return
    # their paths for a custom band. flip: mirrors a band about its centre.
    #
    # Adapted from cult-ui's svg-bands (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A named band across its container
    #   <%= cult_ui_svg_bands(shape: :castle_wall_band) %>
    #
    # @example A zigzag with eight teeth, mirrored for a bottom trim
    #   <%= cult_ui_svg_bands(shape: :zigzag_sawtooth_band, teeth: 8, flip: :vertical) %>
    #
    # @example A custom battlement from the path builder
    #   <%= cult_ui_svg_bands(
    #         path: Community::CultUiSvgBands::Shapes.castle_wall_band_path(6),
    #         view_box: "0 0 2400 180", title: "Custom battlement") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_svg_bands

      FLIPS = %i[none vertical horizontal both].freeze
      DEFAULT_TITLE = "Decorative section shape"

      AGENT_RULES = [
        "shape: names one of 22 bands: flat_single_angle_band, castle_wall_band, symmetric_v_band, " \
        "notched_top_band, zigzag_sawtooth_band, center_tab_band, diagonal_slash_band, arrow_chevron_band, " \
        "staircase_band, stepped_left_steep_right_band, stepped_inset_frame, angled_corner_panel, " \
        "dual_side_notch_frame, top_band_steep_right, top_band_steep_both, top_band_steep_left, " \
        "bottom_band_steep_right, wavy_bottom_edge, center_tab_top_band, tall_angled_hero_panel, " \
        "pyramid_step_band, pyramid_step_band_lots_of_steps.",
        "path: and view_box: draw a custom closed path instead of a named band; build the path with " \
        "Community::CultUiSvgBands::Shapes.castle_wall_band_path(teeth) or zigzag_sawtooth_band_path(teeth).",
        "The SVG is w-full: its container sets the width and the viewBox sets the height. A max-h-* class " \
        "holds it to a height, centred. The outline is one viewBox unit wide."
      ].freeze

      style :shape, default: :flat_single_angle_band, variants: Shapes::TABLE.keys,
                    doc: "Which named band to draw, the original's export in snake_case."
      style :flip, default: :none, variants: FLIPS,
                   doc: "none, vertical, horizontal or both: mirrors the band about its centre."

      option :path, :string, doc: "A closed path to draw in place of a named band, in the viewBox's units."
      option :view_box, :string, doc: "The viewBox of a custom path, such as \"0 0 2400 180\"; required with path:."
      option :title, :string, doc: "The accessible name; a named band's own title, else \"#{DEFAULT_TITLE}\"."
      option :teeth, :integer, default: 12, doc: "The zigzag band's tooth count (2 or more); other bands ignore it."

      part "cult-ui-svg-bands", "The SVG, titled with the band's name"

      private

      def custom? = path.present?

      def entry = Shapes::TABLE.fetch(shape.to_sym)

      def band_title = title.presence || (custom? ? DEFAULT_TITLE : entry[:title])

      def drawing
        return [ [ :path, { d: path, stroke: "currentColor" }, nil ] ] if custom?

        Shapes.drawing(shape.to_sym, teeth: teeth)
      end

      def svg_attributes
        view_box_value = custom? ? view_box : entry[:view_box]
        root_attributes(fill: "none", viewBox: view_box_value, xmlns: "http://www.w3.org/2000/svg", role: "img")
      end

      # One element of the drawing; a group holds its children.
      def draw_element(tag, attributes, children)
        content = children ? safe_join(children.map { |child| draw_element(*child) }) : ""
        element_tag(tag, content, **attributes)
      end
    end
  end
end
