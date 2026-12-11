# frozen_string_literal: true

module Community
  module CultUiHaloSegmented
    # A segmented control: one of a few options is chosen at a time, and a
    # raised thumb slides under the chosen one on a spring. The options are
    # Poetry's toggle group (a radiogroup of radio items, arrow keys moving
    # focus and Space or Enter choosing), set in a frosted pill track with a
    # gradient rim glowing along its lower edge. Pressing the chosen option
    # again keeps it chosen.
    #
    # The server renders the chosen option. Until the controller connects,
    # that option wears the thumb's look itself, so the first paint has the
    # choice; the controller then places the thumb under it and slides it
    # from there on each new choice.
    #
    # Adapted from cult-ui's halo-segmented (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example Day, Week and Month, on Week
    #   <%= cult_ui_halo_segmented(label: "Time range", value: "week", items: [
    #         { value: "day", label: "Day" },
    #         { value: "week", label: "Week" },
    #         { value: "month", label: "Month" }
    #       ]) %>
    # @example A solid track with an option that cannot be chosen
    #   <%= cult_ui_halo_segmented(label: "View", translucent: false, items: [
    #         { value: "list", label: "List" },
    #         { value: "board", label: "Board" },
    #         { value: "timeline", label: "Timeline", disabled: true }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_segmented

      IDENTIFIER = "community--cult-ui-halo-segmented"

      AGENT_RULES = [
        "items: is a list of { value:, label:, disabled: } hashes; value: is the chosen item's value, the first " \
        "item's when blank. Name the control with label:.",
        "One item is always chosen: pressing the chosen item again keeps it. A new choice dispatches " \
        "community--cult-ui-halo-segmented:change with detail { value }; listen for that, not for the toggle " \
        "group's own event.",
        "An element whose data-cult-ui-halo-segmented-for names the root's id shows the chosen value as its text."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            action :change, on: "poetry:toggle-group:change"
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :track do
          controller(IDENTIFIER.to_sym) { target :track }
        end
        on :thumb do
          controller(IDENTIFIER.to_sym) { target :thumb }
        end
      end

      option :items, ActiveModel::Type::Value.new,
             doc: "The options, a list of { value:, label:, disabled: } hashes: value: is what the change event " \
                  "carries, label: the option's text (the value when blank), disabled: true keeps it from being chosen."
      option :value, :string, doc: "The chosen option's value; the first option's when blank. A value no option " \
                                   "has leaves none chosen and no thumb."
      option :label, :string, doc: "The control's accessible name."
      option :translucent, :boolean, default: true,
                                     doc: "A frosted track the rim shows through; false paints it solid."
      option :disabled, :boolean, default: false, doc: "Disables every option."

      part "cult-ui-halo-segmented", "The pill frame the rim shows through; the controller rides here",
           states: {
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] },
             "data-placed" => "the controller has placed the thumb under the chosen option, which shows it and lets it move"
           }
      part "cult-ui-halo-segmented-rim", "The rim layer, clipped to the frame's pill"
      part "cult-ui-halo-segmented-glow", "The rim's lower half, holding the blobs"
      part "cult-ui-halo-segmented-blob-primary", "The wide blob, travelling over 6 seconds"
      part "cult-ui-halo-segmented-blob-secondary", "The warm blob, travelling over 5 seconds"
      part "cult-ui-halo-segmented-surface", "The bordered frosted track"
      part "cult-ui-halo-segmented-track", "The padded row holding the thumb and the options"
      part "cult-ui-halo-segmented-thumb", "The raised pill under the chosen option, placed by the controller",
           vars: {
             "--cult-ui-halo-segmented-thumb-x" => "the thumb's offset from the track's left edge, written by the controller",
             "--cult-ui-halo-segmented-thumb-width" => "the thumb's width, the chosen option's, written by the controller"
           }
      part "toggle-group", "Poetry's toggle group: the radiogroup of options, laid over the thumb"

      # Raises without options.
      # @api private
      def before_render
        raise ArgumentError, "CultUiHaloSegmented items: must hold at least one item" if entries.empty?
      end

      # The frame's attributes: its translucency.
      def root_attributes
        super("data-translucent" => translucent.to_s)
      end

      private

      # The options as hashes with string values and a label.
      def entries
        @entries ||= Array(items).map do |item|
          item = item.to_h.symbolize_keys
          option_value = item[:value].to_s
          { value: option_value, label: item[:label].presence || option_value, disabled: item[:disabled] == true }
        end
      end

      # The chosen option's value.
      def selected = value.nil? ? entries.first[:value] : value.to_s

      def surface_attributes
        element_attributes(:surface, { "class" => classnames(css(:surface), (css(:surface_translucent) if translucent)) })
      end

      def rim
        blobs = %i[blob_primary blob_secondary].map { element_tag(:div, "", **element_attributes(_1)) }
        element_tag(:div, element_tag(:div, safe_join(blobs), **element_attributes(:glow)),
                    **element_attributes(:rim, { "aria-hidden" => "true" }))
      end
    end
  end
end
