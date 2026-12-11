# frozen_string_literal: true

module Community
  module CultUiGradientButtonGroup
    # A layered nav of icon buttons on a raised gradient tray, with a theme
    # toggle beside it. The selected button sits in a recessed well inside
    # a spinning mint-and-lime conic ring; a click on another button slides
    # the well and ring there on a spring, settles its face, and dispatches
    # a change event with the button's id. The server renders the selected
    # button (aria-current) and the toggle's sun or moon and name follow the
    # page's .dark class in CSS, so every state is right before any script.
    #
    # Adapted from cult-ui's gradient-button-group (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # keeps its four buttons and the selection inside the component; this
    # one takes the buttons as items: and the selection as active:.
    #
    # @example The original's four buttons
    #   <%= cult_ui_gradient_button_group %>
    # @example A host's own buttons, with Poetry icons
    #   <%= cult_ui_gradient_button_group(label: "Mail", active: "inbox", items: [
    #         { id: "inbox", label: "Inbox", icon: :inbox },
    #         { id: "sent", label: "Sent", icon: :send },
    #         { id: "archive", label: "Archive", icon: :archive }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_gradient_button_group

      IDENTIFIER = "community--cult-ui-gradient-button-group"

      # The original's own glyphs, drawn on a 24 unit grid with a 1.5 stroke:
      # its four nav icons, and the toggle's sun and moon.
      GLYPHS = {
        dashboard: [
          [ :rect, { "x" => "3", "y" => "3", "width" => "7", "height" => "7", "rx" => "1" } ],
          [ :rect, { "x" => "14", "y" => "3", "width" => "7", "height" => "7", "rx" => "1" } ],
          [ :rect, { "x" => "3", "y" => "14", "width" => "7", "height" => "7", "rx" => "1" } ],
          [ :rect, { "x" => "14", "y" => "14", "width" => "7", "height" => "7", "rx" => "1" } ]
        ],
        analytics: [
          [ :line, { "x1" => "8", "y1" => "17", "x2" => "8", "y2" => "11" } ],
          [ :line, { "x1" => "12", "y1" => "17", "x2" => "12", "y2" => "7" } ],
          [ :line, { "x1" => "16", "y1" => "17", "x2" => "16", "y2" => "13" } ]
        ],
        layers: [
          [ :path, { "d" => "M12 2L2 7l10 5 10-5-10-5z" } ],
          [ :path, { "d" => "M2 17l10 5 10-5" } ],
          [ :path, { "d" => "M2 12l10 5 10-5" } ]
        ],
        storage: [
          [ :path, { "d" => "M4 4h16v6H4z" } ],
          [ :path, { "d" => "M4 14h16v6H4z" } ],
          [ :circle, { "cx" => "7", "cy" => "7", "r" => "1", "fill" => "currentColor" } ],
          [ :circle, { "cx" => "7", "cy" => "17", "r" => "1", "fill" => "currentColor" } ]
        ],
        sun: [
          [ :circle, { "cx" => "12", "cy" => "12", "r" => "4" } ],
          [ :path, { "d" => "M12 2v2" } ], [ :path, { "d" => "M12 20v2" } ],
          [ :path, { "d" => "M4.93 4.93l1.41 1.41" } ], [ :path, { "d" => "M17.66 17.66l1.41 1.41" } ],
          [ :path, { "d" => "M2 12h2" } ], [ :path, { "d" => "M20 12h2" } ],
          [ :path, { "d" => "M6.34 17.66l-1.41 1.41" } ], [ :path, { "d" => "M19.07 4.93l-1.41 1.41" } ]
        ],
        moon: [
          [ :path, { "d" => "M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" } ]
        ]
      }.freeze

      # The original's drawings an item's glyph: may name.
      ITEM_GLYPHS = %i[dashboard analytics layers storage].freeze

      # The original's four buttons.
      DEFAULT_ITEMS = [
        { id: "dashboard", label: "Dashboard", glyph: :dashboard },
        { id: "analytics", label: "Analytics", glyph: :analytics },
        { id: "layers", label: "Layers", glyph: :layers },
        { id: "storage", label: "Storage", glyph: :storage }
      ].freeze

      AGENT_RULES = [
        "items: is a list of { id:, label:, icon: } hashes; icon: is a Poetry icon name. glyph: in place of icon: " \
        "names one of the original's drawings: dashboard, analytics, layers or storage. Without items: it shows " \
        "the original's four.",
        "active: is the selected item's id, rendered by the server as aria-current; a click selects another and " \
        "dispatches community--cult-ui-gradient-button-group:change with detail { id }.",
        "The toggle beside the nav flips the .dark class on <html>; render poetry_color_scheme_script in the layout " \
        "head so the choice is stored and applied before first paint."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
          end
        end
        on :item do
          controller(IDENTIFIER.to_sym) do
            target :item
            action :select, on: :click
          end
        end
        on :indicator do
          controller(IDENTIFIER.to_sym) { target :indicator }
        end
        on :toggle do
          controller(IDENTIFIER.to_sym) { action :toggle_theme, on: :click }
        end
      end

      option :items, ActiveModel::Type::Value.new,
             doc: "The buttons, a list of { id:, label:, icon: } hashes: id: is what the change event carries, " \
                  "label: the button's name, icon: a Poetry icon name, or glyph: one of the original's drawings " \
                  "(dashboard, analytics, layers, storage). The original's four when blank."
      option :active, :string, doc: "The selected item's id; the first item's when blank."
      option :label, :string, doc: "The nav's accessible name; \"Main\" when blank."

      part "cult-ui-gradient-button-group", "The centred row; the controller rides here"
      part "cult-ui-gradient-button-group-body", "The scaled row holding the bezel, the nav and the toggle"
      part "cult-ui-gradient-button-group-bezel", "The rim drawn round the nav and the toggle"
      part "cult-ui-gradient-button-group-nav", "The named nav: the raised gradient tray of buttons"
      part "cult-ui-gradient-button-group-item", "One icon button; its value is the item's id, and the selected " \
                                                 "one carries aria-current=\"page\""
      part "cult-ui-gradient-button-group-indicator", "The selected button's well, ring and inner gap, slid by the controller"
      part "cult-ui-gradient-button-group-well", "The recessed well under the ring"
      part "cult-ui-gradient-button-group-ring", "The ring's frame, clipping the spinning gradient"
      part "cult-ui-gradient-button-group-spin", "The conic gradient that turns once every 3 seconds"
      part "cult-ui-gradient-button-group-gap", "The thin dark channel between the ring and the face"
      part "cult-ui-gradient-button-group-face", "The button's face, settling to full size and opacity when selected"
      part "cult-ui-gradient-button-group-edge", "The face's 1 px edge, shown once the indicator has arrived"
      part "cult-ui-gradient-button-group-glyph", "The icon's holder"
      part "cult-ui-gradient-button-group-tray", "The toggle's place beside the nav"
      part "cult-ui-gradient-button-group-toggle", "The theme toggle: a sun in dark, a moon in light"
      part "cult-ui-gradient-button-group-to-dark", "The toggle's name in light mode"
      part "cult-ui-gradient-button-group-to-light", "The toggle's name in dark mode"

      # Raises for items the group cannot draw or an active: no item has.
      # @api private
      def before_render
        raise ArgumentError, "items: must hold at least one item" if entries.empty?

        entries.each do |entry|
          raise ArgumentError, "each item needs an id: and a label:" if entry[:id].blank? || entry[:label].blank?
          raise ArgumentError, "each item needs an icon: or a glyph:" if entry[:icon].blank? && entry[:glyph].blank?
          raise ArgumentError, "glyph: takes #{ITEM_GLYPHS.join(", ")}" if entry[:glyph] && !ITEM_GLYPHS.include?(entry[:glyph])
        end
        raise ArgumentError, "item ids must be unique" if entries.map { |entry| entry[:id] }.uniq.size != entries.size
        raise ArgumentError, "active: #{active.inspect} names no item" if active.present? && entries.none? { |entry| entry[:id] == active.to_s }
      end

      # The buttons, read from items: (or the original's four) with string ids.
      #
      # @return [Array<Hash>]
      def entries
        @entries ||= Array(items.presence || DEFAULT_ITEMS).map do |item|
          item = item.to_h.transform_keys(&:to_sym)
          { id: item[:id].to_s, label: item[:label].to_s, icon: item[:icon].presence&.to_sym, glyph: item[:glyph].presence&.to_sym }
        end
      end

      # The selected item's id.
      #
      # @return [String]
      def active_id = active.presence&.to_s || entries.first[:id]

      # The nav's attributes.
      # @api private
      def nav_attributes
        element_attributes(:nav, { "aria-label" => label.presence || t("community.cult_ui_gradient_button_group.label", default: "Main") })
      end

      # One button, with its indicator (shown while selected) and its face.
      # @api private
      def item_tag(entry)
        markup = { "type" => "button", "value" => entry[:id], "aria-label" => entry[:label],
                   "aria-current" => (entry[:id] == active_id ? "page" : nil) }.compact
        element_tag(:button, **element_attributes(:item, markup)) do
          safe_join([ indicator_tag, face_tag(entry) ])
        end
      end

      # The theme toggle's words, from the server.
      # @api private
      def to_dark_text = t("community.cult_ui_gradient_button_group.to_dark", default: "Switch to dark mode")

      # @api private
      def to_light_text = t("community.cult_ui_gradient_button_group.to_light", default: "Switch to light mode")

      # An inline SVG of one of the original's glyphs.
      # @api private
      def glyph(name, size, **attrs)
        shapes = GLYPHS.fetch(name).map { |tag_name, shape| content_tag(tag_name, "", shape) }
        content_tag(:svg, safe_join(shapes), { "width" => size.to_s, "height" => size.to_s, "viewBox" => "0 0 24 24",
                                               "fill" => "none", "stroke" => "currentColor", "stroke-width" => "1.5",
                                               "aria-hidden" => "true", "focusable" => "false" }.merge(attrs))
      end

      private

      def indicator_tag
        element_tag(:span, **element_attributes(:indicator, { "aria-hidden" => "true" })) do
          safe_join([
            element_tag(:span, "", **element_attributes(:well)),
            element_tag(:span, **element_attributes(:ring)) { element_tag(:span, "", **element_attributes(:spin)) },
            element_tag(:span, "", **element_attributes(:gap))
          ])
        end
      end

      def face_tag(entry)
        element_tag(:span, **element_attributes(:face)) do
          safe_join([
            element_tag(:span, "", **element_attributes(:edge)),
            element_tag(:span, **element_attributes(:glyph)) { icon_tag(entry) }
          ])
        end
      end

      def icon_tag(entry)
        return glyph(entry[:glyph], 24) if entry[:glyph]

        render Poetry::Ui::Icon::Component.new(name: entry[:icon], class: css(:icon))
      end
    end
  end
end
