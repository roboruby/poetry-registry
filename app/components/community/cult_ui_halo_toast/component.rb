# frozen_string_literal: true

module Community
  module CultUiHaloToast
    # A toast on a halo card: a title and a description over a frosted
    # surface on an animated gradient rim, in one of three rim palettes
    # (default, success, destructive), whose words fade in glyph by glyph
    # when it arrives, the description a little after the title. The card
    # lights while the pointer is over it or focus is inside it, a light
    # running along its rim. With close_button: an X at the card's top right
    # dismisses it.
    #
    # It is Poetry's toast with the halo card as its content: the toaster
    # stacks it, holds it past its limit, times it out after duration:
    # (paused while it is hovered or focused), closes it on Escape and
    # announces its title and description once, politely for a status and
    # assertively for an alert. Those words sit in the toast's own title and
    # description, out of sight, where the announcement and a screen reader
    # read them whole; the card draws them glyph by glyph.
    #
    # Adapted from cult-ui's halo-toast (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # renders its surface into another toaster from a script; here a
    # <template> holds the rendered toast and poetry_toast_trigger stamps it
    # into Poetry's toaster, or a Turbo Stream appends it there.
    #
    # @example A button that pushes a toast into the page's toaster
    #   <%= poetry_toast_trigger(template: "saved-toast") { "Save" } %>
    #   <template id="saved-toast">
    #     <%= cult_ui_halo_toast(title: "Saved to workspace", description: "Your changes are synced.") %>
    #   </template>
    #   <%= poetry_toaster %>
    #
    # @example An alert in the destructive palette, from a Turbo Stream
    #   <%= turbo_stream.append("poetry-toaster") do %>
    #     <%= cult_ui_halo_toast(title: "Something went wrong", description: "Try again.",
    #                            politeness: :alert, rim_variant: :destructive) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_toast

      POLITENESS = %i[status alert].freeze
      RIM_VARIANTS = %i[default success destructive].freeze
      # The glyphs' fade: one every 18 ms, each over 160 ms. The description
      # starts after 0.35 of the title's run.
      GLYPH_STAGGER = 0.018
      GLYPH_DURATION = 0.16
      BODY_LAG = 0.35

      AGENT_RULES = [
        "Render it inside a <template> that poetry_toast_trigger(template:) stamps, or append it to the toaster " \
        "with turbo_stream.append(\"poetry-toaster\"); the page needs one poetry_toaster.",
        "title: is required; description: is the muted line under it.",
        "politeness: :status for updates a person can read when ready, :alert for failures they must hear about; " \
        "rim_variant: :success or :destructive colours the rim to match.",
        "duration: is in milliseconds (4000 by default); 0 keeps it until it is closed."
      ].freeze

      option :title, :string, required: true, doc: "The title, spelled in glyph by glyph and announced first."
      option :description, :string, doc: "The muted line under the title, spelled in after it."
      option :politeness, :symbol, default: :status,
                                   doc: "status (announced politely, the card named Notification) or alert " \
                                        "(announced assertively, the card named Alert)."
      option :rim_variant, :symbol, default: :default,
                                    doc: "The rim's palette: default (pink, violet and blue), success (greens) or " \
                                         "destructive (reds)."
      option :close_button, :boolean, default: true, doc: "Shows the X at the card's top right, which dismisses it."
      option :duration, :integer, default: 4000,
                                  doc: "How long it stays, in milliseconds, paused while hovered or focused; 0 or " \
                                       "less keeps it until it is closed."
      option :translucent, :boolean, default: true,
                                     doc: "A frosted surface the rim shows through; false paints it solid in the card colour."

      part "cult-ui-halo-toast", "The card inside Poetry's toast, a group named Notification or Alert",
           states: {
             "data-rim-variant" => { condition: "always - rim_variant:", values: RIM_VARIANTS.map(&:to_s) },
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] }
           }
      part "cult-ui-halo-toast-frame", "The 1px frame the rim shows through"
      part "cult-ui-halo-toast-rim", "The rim layer, clipped to the frame's corners"
      part "cult-ui-halo-toast-glow", "The rim's bottom 58%: its opacity rises while the card is lit"
      part "cult-ui-halo-toast-blob-primary", "The widest blob, travelling over 6 seconds"
      part "cult-ui-halo-toast-blob-secondary", "The second blob, travelling over 5 seconds"
      part "cult-ui-halo-toast-blob-tertiary", "The third blob, travelling over 4 seconds"
      part "cult-ui-halo-toast-surface", "The surface holding the words and the close button"
      part "cult-ui-halo-toast-row", "The words beside the close button"
      part "cult-ui-halo-toast-text", "The title over the description, drawn glyph by glyph and hidden from " \
                                      "screen readers, which read the toast's own title and description"
      part "cult-ui-halo-toast-title", "The title's glyphs"
      part "cult-ui-halo-toast-description", "The description's glyphs"
      part "cult-ui-halo-toast-glyph", "One glyph, fading in after the ones before it"
      part "cult-ui-halo-toast-trail", "The light along the rim, shown while the card is lit"
      part "cult-ui-halo-toast-trail-band", "The band the light shows in, masked to the frame's border"
      part "cult-ui-halo-toast-trail-bloom", "The light's soft bloom"
      part "cult-ui-halo-toast-trail-bloom-fill", "The bloom's gradient"
      part "cult-ui-halo-toast-trail-core", "The light's brighter core"
      part "cult-ui-halo-toast-trail-core-fill", "The core's gradient"

      # Raises for a palette or a politeness the toast lacks.
      def before_render
        raise ArgumentError, "CultUiHaloToast politeness: is :status or :alert" unless POLITENESS.include?(politeness&.to_sym)
        return if RIM_VARIANTS.include?(rim_variant&.to_sym)

        raise ArgumentError, "CultUiHaloToast rim_variant: is :default, :success or :destructive"
      end

      # The card: a group named for its politeness, with its palette and its
      # surface's kind.
      def root_attributes
        super("role" => "group", "aria-label" => card_label, "data-rim-variant" => rim_variant.to_s,
              "data-translucent" => translucent.to_s)
      end

      private

      def alert? = politeness.to_sym == :alert

      # Poetry's toast round the card: its own close button gives way to the
      # card's, and its border, fill, padding and shadow to the card's.
      def toast_options
        { duration: duration, politeness: alert? ? :assertive : :polite, show_close_button: false, class: css(:toast) }
      end

      def card_label
        if alert?
          t("community.cult_ui_halo_toast.alert", default: "Alert")
        else
          t("community.cult_ui_halo_toast.notification", default: "Notification")
        end
      end

      def surface_attributes
        element_attributes(:surface, { "class" => classnames(css(:surface), (css(:surface_translucent) if translucent)) })
      end

      # The rim's layer of three blobs.
      def rim
        blobs = %i[blob_primary blob_secondary blob_tertiary].map { element_tag(:div, "", **element_attributes(_1)) }
        element_tag(:div, element_tag(:div, safe_join(blobs), **element_attributes(:glow)),
                    **element_attributes(:rim, { "aria-hidden" => "true" }))
      end

      def trail
        lights = %i[bloom core].map do |name|
          element_tag(:div, element_tag(:div, "", **element_attributes(:"trail_#{name}_fill")), **element_attributes(:"trail_#{name}"))
        end
        element_tag(:div, element_tag(:div, safe_join(lights), **element_attributes(:trail_band)),
                    **element_attributes(:trail, { "aria-hidden" => "true" }))
      end

      # A line of glyphs, each fading in after the ones before it, from
      # +start+ seconds. No whitespace between the spans: it would print as
      # spaces.
      def line(part, text, start = 0)
        glyphs = text.to_s.each_char.with_index.map do |char, index|
          delay = start + (index * GLYPH_STAGGER)
          element_tag(:span, char, **element_attributes(:glyph, delay.zero? ? {} : { "style" => "animation-delay: #{seconds(delay)}" }))
        end
        element_tag(:p, safe_join(glyphs), **element_attributes(part))
      end

      # When the description starts: 0.35 of the title's run, the last
      # glyph's delay plus its fade.
      def description_start
        return 0 if title.to_s.empty?

        ((title.to_s.length - 1) * GLYPH_STAGGER + GLYPH_DURATION) * BODY_LAG
      end

      def seconds(value) = "#{value.round(4)}s"

      # The X: Poetry's ghost icon button in the original's round face,
      # wired to the toast's own dismissal.
      def close_control(toast)
        label = t("community.cult_ui_halo_toast.close", default: "Dismiss notification")
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :icon, label: label, class: css(:close),
                                                 **toast.stimulus_attributes_for(:close))) do
          render Poetry::Ui::Icon::Component.new(name: :x, class: css(:close_icon))
        end
      end
    end
  end
end
