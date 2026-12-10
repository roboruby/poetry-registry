# frozen_string_literal: true

module Community
  module AstryxComponentFieldStatus
    # A status message for a form field: a tinted box saying an error, a
    # warning or a success. Detached, it floats under the control with its own
    # status glyph; attached, it tucks under the control above it, with no
    # glyph, and the control keeps the status affordance. The tints are the
    # theme's status tokens. The root is one div carrying data-type and
    # data-variant.
    #
    # Adapted from Astryx's FieldStatus (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/FieldStatus/FieldStatus.tsx at v0.7.22.
    #
    # @example An error under a field's control
    #   <%= astryx_component_field_status(type: :error, message: "This field is required") %>
    #
    # @example A detached warning with its glyph
    #   <%= astryx_component_field_status(type: :warning, message: "This username is taken", variant: :detached) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_field_status

      TYPES = %i[error warning success].freeze
      VARIANTS = %i[attached detached].freeze
      # The original's status glyphs, by their Lucide names.
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze

      AGENT_RULES = [
        "type: (error, warning, success) sets the tint and the glyph; the message says the status in words.",
        "attached (the default) sits under the control above it, which must be painted over it; detached floats on its own with a glyph.",
        "It is not a live region: a status rendered after an action is not announced, so tie it to its control with aria-describedby (id:)."
      ].freeze

      option :type, :string, required: true, doc: "The status: error, warning or success."
      option :message, :string, required: true, doc: "The message."
      option :variant, :string, default: "attached", doc: "attached tucks under the control above; detached floats with a glyph."

      part "astryx-component-field-status", "The message box",
           states: {
             "data-type" => { condition: "always", values: TYPES.map(&:to_s) },
             "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) }
           }
      part "astryx-component-field-status-content", "The detached row: glyph and message"
      part "astryx-component-field-status-icon", "The detached glyph's box, one text line tall"

      # The root's attributes: the status and the variant.
      def root_attributes
        super({ "data-type" => type_name, "data-variant" => variant_name })
      end

      # The box: the message, with a glyph before it when detached.
      # @api private
      def call
        element_tag(:div, detached? ? detached_content : message, **root_attributes)
      end

      private

      def type_name = TYPES.include?(type.to_s.to_sym) ? type.to_s : "error"
      def variant_name = VARIANTS.include?(variant.to_s.to_sym) ? variant.to_s : "attached"
      def detached? = variant_name == "detached"

      def detached_content
        glyph = render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(type_name.to_sym)))
        element_tag(:span, safe_join([
          element_tag(:span, glyph, **element_attributes(:icon, { "aria-hidden" => "true" })),
          content_tag(:span, message)
        ]), **element_attributes(:content))
      end
    end
  end
end
