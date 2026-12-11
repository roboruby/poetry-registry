# frozen_string_literal: true

module Community
  module CultUiHaloInput
    # A text field on a frosted fill with a gradient rim that drifts along
    # its bottom edge: Poetry's input in a one-line row (with an optional
    # leading and trailing slot), or with multiline: true Poetry's textarea.
    # The rim, the border and the focus ring belong to the frame, so the
    # field inside wears none of its own. Focus anywhere in the frame draws
    # the ring; invalid: (or aria-invalid) turns the border and ring
    # destructive; translucent: false swaps the frosted fill for a solid one
    # and drops the soft glows.
    #
    # Adapted from cult-ui's halo-input (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A labelled display name
    #   <%= cult_ui_halo_input(name: "display_name", placeholder: "Display name", "aria-label": "Display name") %>
    # @example A notes field
    #   <%= cult_ui_halo_input(multiline: true, name: "notes", placeholder: "Notes", input_class: "min-h-[120px]", "aria-label": "Notes") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_input

      # The caller's attributes the frame keeps; every other one rides on the field.
      WRAPPER_KEYS = %w[class style].freeze

      AGENT_RULES = [
        "type:, name:, value:, placeholder:, disabled:, rows: and every other keyword (id:, aria:, data:) go to the " \
        "field; class: goes to the frame. Give the field a name with a poetry_label for its id or an aria-label.",
        "invalid: or aria: { invalid: true } turns the border and ring destructive.",
        "with_leading and with_trailing put an icon or a control in the one-line row; the multiline form has no slots."
      ].freeze

      renders_one :leading, doc: "An icon or short content before the field (one-line form)."
      renders_one :trailing, doc: "An icon or short content after the field (one-line form)."

      option :multiline, :boolean, default: false, doc: "A textarea (rows 4, growing with its text) in place of the one-line input."
      option :translucent, :boolean, default: true, doc: "A frosted fill the rim's glows show through; false is a solid fill."
      option :invalid, :boolean, default: false, doc: "Marks the field aria-invalid and turns the border and ring destructive."
      option :type, :string, default: "text", doc: "The native type of the one-line input."
      option :name, :string, doc: "The submitted param name."
      option :value, :string, doc: "The field's value."
      option :placeholder, :string, doc: "Hint text shown while the field is empty."
      option :disabled, :boolean, default: false, doc: "Disables the field."
      option :rows, :integer, default: 4, doc: "The textarea's visible rows (multiline)."
      option :input_class, :string, doc: "Classes added to the field."
      option :row_class, :string, doc: "Classes added to the row that holds the field and its slots."

      part "cult-ui-halo-input", "The frame: the 1px rim box, holding the state its layers read",
           states: {
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] },
             "data-invalid" => { condition: "always - invalid: or aria-invalid", values: %w[true false] },
             "data-multiline" => { condition: "always - multiline:", values: %w[true false] }
           }
      part "cult-ui-halo-input-rim", "The rim layer, clipped to the frame's round"
      part "cult-ui-halo-input-glows", "The two soft radial glows, there while translucent"
      part "cult-ui-halo-input-glow-warm", "The pink glow rising from the bottom"
      part "cult-ui-halo-input-glow-cool", "The blue glow falling from the top left"
      part "cult-ui-halo-input-glow", "The rim's bottom half, holding the blobs"
      part "cult-ui-halo-input-blob-primary", "The wide blob, travelling over 6 seconds"
      part "cult-ui-halo-input-blob-secondary", "The warm blob, travelling over 5 seconds"
      part "cult-ui-halo-input-surface", "The bordered fill, with the focus ring"
      part "cult-ui-halo-input-content", "The layer that keeps the row above the surface's highlight"
      part "cult-ui-halo-input-row", "The padded row holding the field and its slots"
      part "cult-ui-halo-input-leading", "The slot before the field"
      part "cult-ui-halo-input-trailing", "The slot after the field"

      # The frame: its state, and the caller's class and style (every other
      # attribute rides on the field).
      def root_attributes
        attrs = super(
          "data-translucent" => translucent.to_s,
          "data-invalid" => invalid?.to_s,
          "data-multiline" => multiline.to_s
        )
        attrs.except(*(passed_keys - WRAPPER_KEYS))
      end

      private

      def passed_keys = @html_attributes.to_attributes.keys.map(&:to_s)

      def passed = @passed ||= @html_attributes.to_attributes.except(*WRAPPER_KEYS).symbolize_keys

      def invalid? = invalid || [ true, "true" ].include?(passed[:"aria-invalid"])

      def surface_attributes
        element_attributes(:surface, { "class" => classnames(css(:surface), (css(:surface_translucent) if translucent), (css(:surface_invalid) if invalid?)) })
      end

      def field
        if multiline
          render(Poetry::Ui::Textarea::Component.new(**field_options(css(:textarea)), rows: rows))
        else
          render(Poetry::Ui::Input::Component.new(**field_options(css(:input)), type: type))
        end
      end

      def field_options(base)
        passed.except(:"aria-invalid", :aria).merge(
          name: name, value: value.presence, placeholder: placeholder.presence, disabled: disabled, invalid: invalid?,
          class: classnames(base, input_class)
        )
      end

      def row_attributes
        element_attributes(:row, { "class" => classnames(css(multiline ? :row_multiline : :row_line), row_class) })
      end

      def glows
        element_tag(:div, safe_join([
                      element_tag(:div, "", **element_attributes(:glow_warm)),
                      element_tag(:div, "", **element_attributes(:glow_cool))
                    ]), **element_attributes(:glows))
      end
    end
  end
end
