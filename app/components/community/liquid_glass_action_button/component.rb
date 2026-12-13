# frozen_string_literal: true

module Community
  module LiquidGlassActionButton
    # A button for one async action, made of liquid glass: Poetry's button is
    # the glass's host. Its arrow floats apart from the body as a glass
    # droplet; a press melts the droplet into the body and it stays merged.
    # While the action runs the label changes to pending_label: and a spinner
    # turns where the arrow was; on success it changes to success_label: and a
    # check draws itself in as the glass swells once. A failed action splits
    # the droplet off again and error_label: takes the label's place until the
    # next press. Every new label comes in letter by letter. The server
    # renders the idle button; the glass, drawn by the core's controller,
    # takes over once its first frame is drawn, and without WebGL2 the CSS
    # look stays (a divider in place of the droplet).
    #
    # The action is the page's: the controller dispatches
    # community--liquid-glass-action-button:action, and a listener that gives
    # event.detail.waitUntil a promise keeps the button pending until it
    # settles (a rejection is a failure); with no promise it succeeds at once.
    # With sweep: the page turns behind a wave of colour on the success.
    #
    # Adapted from Liquid Glass's GlassActionButton (MIT, Copyright (c) 2026
    # Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    # The glass is liquid-glass-liquid-glass, composed through its seam.
    #
    # @example A tinted button with pending and success labels
    #   <%= liquid_glass_action_button(material: :tinted, class: "bg-primary text-primary-foreground",
    #                                  pending_label: "Deploying", success_label: "Deployed") { "Deploy" } %>
    # @example A plus in the droplet, splitting off again after two seconds
    #   <%= liquid_glass_action_button(icon: :plus, success_label: "Added", reset_after: 2000) { "Add to cart" } %>
    # @example The page turns behind a blue wave from the button
    #   <%= liquid_glass_action_button(size: :lg, sweep: { from: :center, colors: %w[#0b3fb8 #0a6cff #5aa9ff #d6e9ff] }) { "Publish" } %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_action_button

      GLASS = Community::LiquidGlassLiquidGlass::Component
      MATERIALS = %i[clear tinted].freeze
      SIZES = %i[sm md lg].freeze
      SIDES = %w[top bottom left right center].freeze
      IDENTIFIER = :"community--liquid-glass-action-button"
      # The spinner's and the check's strokes: the original's own paths.
      SPINNER = "M21 12a9 9 0 1 1-6.22-8.56"
      CHECK = "M4.5 12.75l6 6 9-13.5"

      AGENT_RULES = [
        "The idle label is the content block, plain text: liquid_glass_action_button { \"Deploy\" }.",
        "Listen for community--liquid-glass-action-button:action; give event.detail.waitUntil the action's promise " \
        "to stay pending until it settles (a rejection splits the droplet off again and shows error_label:).",
        "Tinted glass takes its colour from the button's own background: material: :tinted with a bg-* and a text-* class.",
        "Give sweep: to the one action that turns the whole page; one per page, not one per button."
      ].freeze

      use_stimulus do
        on :root do
          controller(IDENTIFIER) do
            register
            value :pending_label, if: :pending_label
            value :success_label, if: :success_label
            value :error_label, if: :error_label
            value :reset_after, from: :reset_after_ms
            value :reset_key, if: :reset_key
            value :sweep, true, if: :sweep?
            value :sweep_from, from: :sweep_side, if: :sweep?
            value :sweep_colors, from: :sweep_colors_json, if: :sweep_colors?
            action :command, on: :command
            action :press, on: :click
          end
        end
        on :label do
          controller(IDENTIFIER) { target :label }
        end
        on :sizer do
          controller(IDENTIFIER) { target :sizer }
        end
        on :words do
          controller(IDENTIFIER) { target :words }
        end
        on :drop do
          controller(IDENTIFIER) { target :drop }
        end
        on :glyph do
          controller(IDENTIFIER) { target :glyph }
        end
        on :announcer do
          controller(IDENTIFIER) { target :status }
        end
      end

      style :material, default: :clear, required: true, variants: MATERIALS,
                       doc: ":clear bends the page behind it; :tinted is painted in the button's own bg-* class."
      style :size, default: :md, required: true, variants: SIZES,
                   doc: ":sm (32px), :md (40px) or :lg (48px) tall, with the type and the droplet to match."

      option :pending_label, :string, doc: "The label while the action runs (the idle label when unset)."
      option :success_label, :string, doc: "The label once the action has succeeded (the idle label when unset)."
      option :error_label, :string, doc: "Replaces the idle label after a failure, until the next press."
      option :reset_after, :integer, default: 0,
                                     doc: "Milliseconds after a success before the droplet splits off again; 0 stays merged."
      option :reset_key, :string, doc: "Change it (a Turbo morph) to return to idle: the droplet splits off again."
      option :icon, :symbol, default: :"arrow-right", doc: "A Lucide icon's name: the droplet's idle icon."
      option :tint, :float, doc: "Clear glass: how much tint covers what it shows, 0 (none) to 1 (solid); 0.6 when unset."
      option :sweep, ActiveModel::Type::Value.new,
             doc: "true, or { from: :top | :bottom | :left | :right | :center, colors: [four hex colours] }: on a " \
                  "success the page turns behind a wave of colour."
      option :disabled, :boolean, default: false, doc: "Disables the button: faded, and the glass keeps still."

      validates :reset_after, numericality: { greater_than_or_equal_to: 0 }
      validates :tint, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }, allow_nil: true
      validate :sweep_is_valid

      part "liquid-glass-action-button", "The button: Poetry's, as the glass's host",
           states: {
             "data-state" => { condition: "always - where the action is", values: %w[idle pending success] },
             "data-material" => { condition: "always - material:", values: MATERIALS.map(&:to_s) },
             "data-liquid-glass-ready" => { condition: "once the glass's first frame is drawn" },
             "data-liquid-glass-tone" => { condition: "clear glass, once measured: the colour it ends up",
                                           values: %w[light dark] }
           }
      part "liquid-glass-action-button-label", "The label's box, faded at its edges, which springs to the new text's width"
      part "liquid-glass-action-button-sizer", "The label's text, unseen, which the box's width follows"
      part "liquid-glass-action-button-words", "The label's words, which change letter by letter"
      part "liquid-glass-action-button-spacer", "Room at the end of the body for the droplet while it is apart"
      part "liquid-glass-action-button-fallback", "The divider of the CSS look, hidden once the glass draws"
      part "liquid-glass-action-button-drop", "The droplet's place at the end of the button"
      part "liquid-glass-action-button-glyph", "One of the droplet's marks: the icon, the spinner or the check"
      part "liquid-glass-action-button-announcer", "Announces the pending, success and error labels"

      # The label is the content.
      # @api private
      def before_render
        return if text.present?

        raise ArgumentError, "liquid_glass_action_button needs its idle label as the block: " \
                             "liquid_glass_action_button { \"Deploy\" }"
      end

      # The root: the state it starts in, and the quick tempo its labels change in.
      def root_attributes
        super({ "data-state" => "idle", "data-material" => material.to_s, "data-liquid-glass-tempo" => "quick" })
      end

      private

      def text = @text ||= helpers.strip_tags(content.to_s).squish
      def size_name = size.to_sym
      def reset_after_ms = reset_after.to_i
      def sweep? = sweep.present? && sweep != false
      def sweep_options = sweep.is_a?(Hash) ? sweep.symbolize_keys : {}
      def sweep_side = sweep_options[:from].to_s.presence || "top"
      def sweep_colors? = sweep? && sweep_options[:colors].present?
      def sweep_colors_json = Array(sweep_options[:colors]).map(&:to_s).to_json
      def sized(name) = css(:"#{name}_#{size_name}")

      def sweep_is_valid
        return unless sweep?
        return if sweep == true || (sweep.is_a?(Hash) && SIDES.include?(sweep_side) && sweep_colors_valid?)

        errors.add(:sweep, "must be true or { from: #{SIDES.join(' | ')}, colors: [four colours] }")
      end

      def sweep_colors_valid? = sweep_options[:colors].blank? || Array(sweep_options[:colors]).size == 4

      # Poetry's button rendered as this item's root, as the glass's host: the core's controller and
      # values (the droplet apart), joined with this item's and the caller's. The ghost variant brings
      # the least of Poetry's own look: the glass, the fallback and the sizes are this item's. It is
      # always a button; the action never leaves the page.
      def button_options
        glass = { data: GLASS.host_data(material: material, tint: tint, droplet: :apart).compact }
        Poetry::Core::HTML::Attributes.merged(glass, root_attributes.except("data-component")).symbolize_keys.merge(
          identity: self.class.component_title, variant: :ghost, size: :default, type: :button, disabled: disabled
        )
      end

      # The canvas the glass is drawn in; the core's controller makes it the button's first child.
      def canvas_tag = element_tag(:canvas, "", **GLASS.canvas_attributes)

      # An SVG of one stroked path, with the original's stroke widths.
      def stroke_svg(path_d, width:, **path_attributes)
        element_tag(:svg, element_tag(:path, "", d: path_d, **path_attributes),
                    viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": width,
                    "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true")
      end

      # One of the droplet's marks; the controller shows the one of the state.
      def glyph_tag(state, content, shown: false)
        element_tag(:span, content, **element_attributes(:glyph, { "data-for" => state, "hidden" => (shown ? nil : true) }.compact))
      end

      # The droplet's three marks, the idle one showing: the icon, the spinner and the check.
      def glyph_tags
        safe_join([
          glyph_tag("idle", helpers.poetry_icon(name: icon.to_sym), shown: true),
          glyph_tag("pending", stroke_svg(SPINNER, width: 2.5, "data-liquid-glass-spin": "")),
          glyph_tag("success", stroke_svg(CHECK, width: 2.5, "data-liquid-glass-draw": ""))
        ])
      end
    end
  end
end
