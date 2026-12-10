# frozen_string_literal: true

require "cgi"

module Community
  module CultUiHaloButton
    # A pill button on an animated gradient rim: three blurred blobs travel
    # along the bottom of a 1px frame behind a frosted face. While the
    # button is hovered or focused the rim brightens, the fill firms up and
    # the border and shadow deepen. A plain-text label fades in letter by
    # letter when the button renders, and loading: swaps it for
    # loading_text: and shows a small round spinner after it. The accessible
    # name stays the whole word. All of it is CSS. Under reduced motion the
    # blobs hold still, the rim is a little dimmer and the letters and the
    # spinner stay put.
    #
    # Adapted from cult-ui's halo-button (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A primary action and its busy twin
    #   <%= cult_ui_halo_button(type: :submit) { "Continue" } %>
    #   <%= cult_ui_halo_button(loading: true, loading_text: "Processing…") { "Save" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_button

      LABEL_STAGGER = 0.018
      LABEL_CHAR_DURATION = 0.16
      LOADING_STAGGER = 0.038
      LOADING_CHAR_DURATION = 0.36
      ROOT_KEYS = %w[class data-slot data-component data-translucent data-loading].freeze

      AGENT_RULES = [
        "The block is the label: a plain string fades in letter by letter, anything with markup (an icon and text) is shown as it is.",
        "Show a pending action with loading: true and loading_text:, set by the server, never a disabled button with a hand-made spinner.",
        "type:, href:, disabled:, label: and every other keyword (data:, aria:, id:) go to the button; class: goes to the wrapper."
      ].freeze

      option :translucent, :boolean, default: true,
                                     doc: "A frosted face the rim shows through; false paints it solid in the card colour."
      option :loading, :boolean, default: false,
                                 doc: "Pending: aria-busy, the button disabled, loading_text: in place of the label and a round spinner after it."
      option :loading_text, :string, default: "Working…", doc: "The label shown while loading."
      option :loading_stagger, :float, default: LOADING_STAGGER, doc: "Seconds between the loading text's letters."
      option :loading_char_duration, :float, default: LOADING_CHAR_DURATION,
                                             doc: "Seconds each letter of the loading text takes to fade in."
      option :stagger_label, :boolean, default: true,
                                       doc: "Fades a plain-text label in letter by letter; ignored for a label with markup."
      option :type, :symbol, default: :button, doc: "The native button type."
      option :href, :string, doc: "Renders the button as a link to this address."
      option :disabled, :boolean, default: false, doc: "Disables the button."
      option :label, :string, doc: "The accessible name, for a button whose content is not text."

      part "cult-ui-halo-button", "The wrapper holding the rim and the button",
           states: {
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] },
             "data-loading" => { condition: "always - loading:", values: %w[true false] }
           }
      part "cult-ui-halo-button-frame", "The 1px pill frame the rim shows through"
      part "cult-ui-halo-button-rim", "The rim layer, clipped to the pill"
      part "cult-ui-halo-button-glow", "The rim's bottom half: its opacity rises while the button is hovered or focused"
      part "cult-ui-halo-button-blob-primary", "The widest blob, travelling over 6 seconds"
      part "cult-ui-halo-button-blob-secondary", "The warm blob, travelling over 5 seconds"
      part "cult-ui-halo-button-blob-tertiary", "The cool blob, travelling over 4 seconds"
      part "cult-ui-halo-button-label", "The label's box, centred in the face"
      part "cult-ui-halo-button-letters", "A label spelled in letter by letter, hidden from screen readers"
      part "cult-ui-halo-button-letter", "One letter of the label"
      part "cult-ui-halo-button-text", "A label shown as it is"
      part "cult-ui-halo-button-trailing", "The round slot after the label, rendered while loading"
      part "cult-ui-halo-button-spinner", "The round disc holding the spinner"
      part "cult-ui-halo-button-spinner-icon", "The turning ring"

      # The wrapper: the state the stylesheet reads. Every other keyword the
      # caller passed rides on the button.
      def root_attributes
        super("data-translucent" => translucent.to_s, "data-loading" => loading.to_s).slice(*ROOT_KEYS)
      end

      private

      # Poetry's button, quiet in every theme, wearing the face's classes.
      def button_options
        extras = html_attributes.to_attributes.except(*ROOT_KEYS).symbolize_keys
        extras.merge(
          variant: :ghost, size: :default, type: type, href: href.presence, disabled: disabled, loading: loading,
          label: label.presence,
          class: classnames(css(:button_face), (css(:button_face_translucent) if translucent))
        )
      end

      def label_text
        if loading
          shown(loading_text, loading_stagger, loading_char_duration)
        else
          text = content.to_s
          return element_tag(:span, content, **element_attributes(:text)) if !stagger_label || text.include?("<")

          shown(CGI.unescapeHTML(text.strip), LABEL_STAGGER, LABEL_CHAR_DURATION)
        end
      end

      # A plain text spelled in, with the whole text beside it for screen
      # readers. Whitespace between the spans would print as spaces.
      def shown(text, stagger, duration)
        return element_tag(:span, text, **element_attributes(:text)) unless stagger_label

        attrs = { "aria-hidden" => "true" }
        attrs["style"] = "--cult-ui-halo-button-letter-duration: #{seconds(duration)}" unless duration == LABEL_CHAR_DURATION
        spans = text.each_char.with_index.map do |char, index|
          delay = index.zero? ? {} : { "style" => "animation-delay: #{seconds(index * stagger)}" }
          element_tag(:span, char, **element_attributes(:letter, delay))
        end
        safe_join([ element_tag(:span, text, class: "sr-only"),
                    element_tag(:span, safe_join(spans), **element_attributes(:letters, attrs)) ])
      end

      def seconds(value) = "#{value.to_f.round(4)}s"

      # The rim: three blurred blobs in the pill's bottom half.
      def rim
        blobs = %i[blob_primary blob_secondary blob_tertiary].map { element_tag(:div, "", **element_attributes(_1)) }
        element_tag(:div, element_tag(:div, safe_join(blobs), **element_attributes(:glow)),
                    **element_attributes(:rim, { "aria-hidden" => "true" }))
      end

      # The original's spinner: a faint full ring under a short arc.
      def spinner_svg
        ring = { "cx" => "12", "cy" => "12", "r" => "9", "fill" => "none", "stroke" => "currentColor", "stroke-width" => "2.25" }
        element_tag(:svg, safe_join([
                      element_tag(:circle, "", **ring, "class" => css(:spinner_track)),
                      element_tag(:circle, "", **ring, "stroke-dasharray" => "14 42", "stroke-linecap" => "round")
                    ]), "class" => css(:spinner_svg), "viewBox" => "0 0 24 24", "aria-hidden" => "true", "focusable" => "false")
      end

      def trailing
        disc = element_tag(:div, element_tag(:span, spinner_svg, **element_attributes(:spinner_icon)),
                           **element_attributes(:spinner, { "aria-hidden" => "true" }))
        element_tag(:div, disc, **element_attributes(:trailing))
      end
    end
  end
end
