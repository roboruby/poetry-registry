# frozen_string_literal: true

module Community
  module CultUiHaloProgress
    # A progress bar on an animated gradient rim: a frosted pill track whose
    # fill follows its value on a spring, or, with no value, a gradient
    # strip that slides along it. The bar is Poetry's progress (its role,
    # aria values and name); this component draws the pill frame and the
    # rim round it, and an optional row above it with the label and the
    # value as a percent.
    #
    # The rim is three things of the original's: a glow along the track's
    # lower half, one blurred blob of blue, violet, cyan and pink travelling
    # back and forth across it, and a frosted track the glow shows through.
    #
    # Adapted from cult-ui's halo-progress (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # animates the fill's scale; here it is the fill's width on a spring
    # easing, so a value changed in the browser animates too.
    #
    # @example A known amount, with its label and percent
    #   <%= cult_ui_halo_progress(value: 64, label: "Uploading", show_value: true) %>
    #
    # @example An amount not known yet
    #   <%= cult_ui_halo_progress(label: "Connecting") %>
    #
    # @example A solid track
    #   <%= cult_ui_halo_progress(value: 30, label: "Syncing", translucent: false) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_progress

      AGENT_RULES = [
        "value: is the amount from 0 to max:; leave it out (nil) when the amount is not known: the bar then slides a " \
        "strip along the track and has no aria-valuenow.",
        "label: is the bar's accessible name and, with show_value:, the caption above it; without a label or a " \
        "value readout nothing is drawn above the bar.",
        "To change the amount in the browser, set the fill's width (the progress-indicator part): it moves on a spring."
      ].freeze

      option :value, :integer, doc: "The amount from 0 to max:. Leave it out when the amount is not known: a gradient " \
                                    "strip slides along the track."
      option :max, :integer, default: 100, doc: "The amount that fills the bar."
      option :label, :string, doc: "The bar's accessible name, printed above it in the caption row. Without one the " \
                                   "name is Progress and nothing is printed."
      option :show_value, :boolean, default: false, doc: "Prints the value as a percent at the end of the caption row. " \
                                                         "Never printed while the amount is not known."
      option :translucent, :boolean, default: true,
                                     doc: "A frosted track the rim shows through; false paints it solid."

      part "cult-ui-halo-progress", "The root: the caption row over the framed bar",
           states: {
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] },
             "data-indeterminate" => "the amount is not known"
           }
      part "cult-ui-halo-progress-row", "The caption row, drawn when there is a label or a readout to show"
      part "cult-ui-halo-progress-label", "The label"
      part "cult-ui-halo-progress-value", "The value as a percent"
      part "cult-ui-halo-progress-frame", "The 1px frame the rim shows through, round the bar"
      part "cult-ui-halo-progress-rim", "The rim layer, clipped to the frame's pill"
      part "cult-ui-halo-progress-glow", "The rim's lower half"
      part "cult-ui-halo-progress-blob", "The blob travelling across the glow over 5.5 seconds"
      part "progress", "Poetry's progress bar, its track and fill restyled by this item"

      # Raises for a max that is not positive.
      def before_render
        raise ArgumentError, "CultUiHaloProgress max: must be positive" unless max.positive?
      end

      def root_attributes
        super("data-translucent" => translucent.to_s, "data-indeterminate" => ("" if indeterminate?))
      end

      private

      def indeterminate? = value.nil?

      def name = label.presence || t("community.cult_ui_halo_progress.progress", default: "Progress")

      def percent = "#{(value.clamp(0, max).to_f / max * 100).round}%"

      def show_row? = label.present? || (show_value && !indeterminate?)

      def row
        parts = []
        parts << element_tag(:span, label, **element_attributes(:label)) if label.present?
        parts << element_tag(:span, percent, **element_attributes(:value)) if show_value && !indeterminate?
        element_tag(:div, safe_join(parts), **element_attributes(:row))
      end

      def rim
        blob = element_tag(:div, "", **element_attributes(:blob))
        element_tag(:div, element_tag(:div, blob, **element_attributes(:glow)),
                    **element_attributes(:rim, { "aria-hidden" => "true" }))
      end

      def bar
        render Poetry::Ui::Progress::Component.new(
          value: value, max: max, label: name, indeterminate: indeterminate?, show_label: false, show_value: false,
          class: css(:bar)
        )
      end
    end
  end
end
