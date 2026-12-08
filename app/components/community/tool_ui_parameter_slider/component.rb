# frozen_string_literal: true

module Community
  module ToolUiParameterSlider
    # A card of tall parameter sliders, fed by a tool's payload: each row is
    # a 48px track with its label on the left and its value on the right,
    # a tinted fill (from zero when the range crosses it), tick marks, and a
    # thin handle that swells on hover and splits around the text it
    # crosses. Reset and Apply sit under the card. Each slider is Poetry's
    # Slider (keyboard, pointer drag, aria) drawn over; the server renders
    # every value, the controller repaints as the values move, Reset
    # restores the payload's values at once, and every button dispatches
    # community--tool-ui-parameter-slider:action with the current values.
    #
    # Adapted from tool-ui's parameter-slider (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Audio levels
    #   <%= tool_ui_parameter_slider(id: "eq", sliders: [
    #         { id: "bass", label: "Bass", min: -12, max: 12, value: 3, unit: "dB" },
    #         { id: "volume", label: "Volume", min: 0, max: 100, value: 70, unit: "%" }]) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_parameter_slider

      TICK_COUNT = 16
      THUMB_HALF = 6.0 # half the original's 12px thumb (w-3)
      EDGE_THRESHOLD = 3
      ALIGNS = %i[left center right].freeze
      VARIANTS = %i[default secondary outline ghost destructive link].freeze
      DEFAULT_ACTIONS = [
        { id: "reset", label: "Reset", variant: :ghost },
        { id: "apply", label: "Apply", variant: :default }
      ].freeze

      AGENT_RULES = [
        "sliders: is a list of { id:, label:, min:, max:, value:, step:, unit:, precision:, disabled: } hashes; ids are unique and min < value range < max.",
        "Buttons only dispatch community--tool-ui-parameter-slider:action with { id, values }; an action with id reset also restores the payload's values. The host page applies them.",
        "An action may take confirm_label: (a second press confirms), shortcut:, icon: (a lucide name), disabled: and loading:.",
        "Each slider submits its value under its id inside a form."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-parameter-slider" do
            register
            value :confirm_timeout, from: :confirm_timeout
            action :release, on: :pointerup, at: :window
            action :repaint, on: "turbo:morph-element", at: :window
            action :escape, on: :keydown, at: :window
          end
        end
        on :row do
          controller :"community--tool-ui-parameter-slider" do
            target :row
            action :update, on: "poetry:slider:change"
            action :press, on: :pointerdown
          end
        end
        on :button do
          controller :"community--tool-ui-parameter-slider" do
            target :button
            action :run, on: :click
          end
        end
      end

      option :sliders, ActiveModel::Type::Value.new, required: true,
                       doc: "The sliders, a list of { id:, label:, min:, max:, value:, step:, unit:, precision:, disabled: } hashes; " \
                            "track_class:, fill_class: and handle_class: on one slider win over the component's."
      option :id, :string, doc: "A stable id for the payload (data-tool-ui-id)."
      option :actions, ActiveModel::Type::Value.new,
                       doc: "The buttons, a list of { id:, label:, variant:, confirm_label:, shortcut:, icon:, disabled:, loading: }; " \
                            "defaults to Reset (ghost) and Apply. An id of reset restores the values."
      option :confirm_timeout, :integer, default: 3000,
                                         doc: "How long, in milliseconds, a button with confirm_label: waits for its second press."
      option :align, :symbol, default: :right, doc: "Where the buttons sit from the sm container width up: left, center or right."
      option :track_class, :string, doc: "Classes for every track's surface (default bg-muted)."
      option :fill_class, :string, doc: "Classes for every fill (default bg-primary/30, dark:bg-primary/40)."
      option :handle_class, :string, doc: "Classes for every handle's bars (default bg-primary)."

      validates :align, inclusion: { in: ALIGNS }

      part "tool-ui-parameter-slider", "The root: the card of sliders and the buttons under it"
      part "tool-ui-parameter-slider-row", "One slider: track, fill, ticks, handle, label and value over a Poetry Slider",
           states: { "data-edge" => "the value sits within 3% of an end: the rest handle hides and the edge glint shows",
                     "data-split" => "the controller found the handle crossing the label or value: the bars part around it" },
           vars: { "--tool-ui-parameter-slider-pos" => "the handle's centre along the track",
                   "--tool-ui-parameter-slider-cut-top" => "how far the upper bar shortens while split",
                   "--tool-ui-parameter-slider-cut-bottom" => "how far the lower bar shortens while split" }
      part "tool-ui-parameter-slider-actions", "The row of buttons under the card"

      private

      # One slider's settings with symbol keys and float bounds.
      def rows
        @rows ||= Array(sliders).map do |entry|
          entry = entry.to_h.transform_keys(&:to_sym)
          min = Float(entry.fetch(:min))
          max = Float(entry.fetch(:max))
          raise ArgumentError, "parameter slider #{entry[:id]}: max must be greater than min" unless max > min

          entry.merge(min:, max:, value: Float(entry.fetch(:value)).clamp(min, max), step: Float(entry[:step] || 1))
        end
      end

      def buttons
        Array(actions.presence || DEFAULT_ACTIONS).map do |entry|
          entry = entry.to_h.transform_keys(&:to_sym)
          variant = entry[:variant].presence&.to_sym
          entry.merge(variant: VARIANTS.include?(variant) ? variant : :default)
        end
      end

      # A button's attributes: its id, its label and its confirm label for
      # the controller's two-step confirm, the shortcut in its name as the
      # original writes it, the host's disabled (data-locked, kept while
      # another action runs) and loading.
      def button_attributes(button)
        label = button[:label].to_s
        attributes = {
          variant: button[:variant], class: css(:button), disabled: button[:disabled].present?,
          label: (button[:shortcut].present? ? "#{label} (#{button[:shortcut]})" : nil),
          "data-action-id": button[:id], "data-label": label, "data-confirm-label": button[:confirm_label].presence,
          "data-shortcut": button[:shortcut].presence, "data-locked": (button[:disabled].present? ? "" : nil),
          "data-loading": (button[:loading].present? ? "" : nil), "aria-busy": (button[:loading].present? ? "true" : nil)
        }
        attributes.compact.merge(stimulus_attributes_for(:button))
      end

      def crosses_zero?(row) = row[:min].negative? && row[:max].positive?

      def percent(row, value = row[:value])
        ((value - row[:min]) / (row[:max] - row[:min]) * 100).clamp(0.0, 100.0)
      end

      def edge?(row) = percent(row) <= EDGE_THRESHOLD || percent(row) >= 100 - EDGE_THRESHOLD

      # The handle's centre: Radix keeps a 12px thumb inside the track by a
      # percent-dependent offset (6px at 0%, -6px at 100%).
      def position(pct) = "calc(#{fmt(pct)}% + #{fmt(THUMB_HALF - (pct * THUMB_HALF / 50))}px)"

      def fill_clip(row)
        value = percent(row)
        if crosses_zero?(row)
          zero = percent(row, 0.0)
          "inset(0 #{right_inset([ value, zero ].max)} 0 #{left_inset([ value, zero ].min)})"
        else
          "inset(0 #{right_inset(value)} 0 0)"
        end
      end

      def left_inset(pct)
        return "0" if pct <= 1e-6
        return "100%" if pct >= 100 - 1e-6

        position(pct)
      end

      def right_inset(pct)
        return "100%" if pct <= 1e-6
        return "0" if pct >= 100 - 1e-6

        "calc(100% - #{position(pct)})"
      end

      def fill_mask(row)
        crosses_zero?(row) ? "linear-gradient(to right, rgba(0,0,0,0.2) 0%, rgba(0,0,0,0.35) 50%, rgba(0,0,0,0.7) 100%)" : "linear-gradient(to right, rgba(0,0,0,0.3) 0%, rgba(0,0,0,0.7) 100%)"
      end

      # Sixteen equal ticks with a subtick between each pair; a range that
      # crosses zero drops the centre tick and the subtick before it.
      def ticks(row)
        crossing = crosses_zero?(row)
        (0..TICK_COUNT).each_with_object([]) do |index, list|
          pct = index * 100.0 / TICK_COUNT
          next if crossing && pct == 50

          if index.positive?
            mid = ((index - 1) * 100.0 / TICK_COUNT + pct) / 2
            list << { pct: mid, kind: :sub } unless crossing && mid == 50
          end
          list << { pct:, kind: (pct.zero? || pct == 100) ? :edge : (!crossing && pct == 50 ? :center : :major) }
        end
      end

      def tick_class(kind)
        { sub: css(:subtick), edge: css(:edge_tick), center: css(:center_tick), major: css(:major_tick) }.fetch(kind)
      end

      def tick_left(pct) = "left: calc(4px + (100% - 8px) * #{fmt(pct / 100)});"

      def display_value(row)
        text = row[:precision] ? format("%.#{row[:precision].to_i}f", row[:value]) : fmt(row[:value])
        text = "+#{text}" if crosses_zero?(row) && row[:value] >= 0
        row[:unit].present? ? "#{text} #{row[:unit]}" : text
      end

      def value_text(row)
        lambda do |value|
          unit = row[:unit].present? ? " #{row[:unit]}" : ""
          if crosses_zero?(row) && value.positive? then "plus #{fmt(value)}#{unit}"
          elsif crosses_zero?(row) && value.negative? then "minus #{fmt(value.abs)}#{unit}"
          else "#{fmt(value)}#{unit}"
          end
        end
      end

      def row_attributes(row)
        { class: class_names(css(:row), row[:disabled] && css(:disabled)), "data-slot": "tool-ui-parameter-slider-row",
          "data-edge": (edge?(row) ? "" : nil), "data-slider-id": row[:id], "data-min": fmt(row[:min]), "data-max": fmt(row[:max]),
          "data-initial": fmt(row[:value]), "data-unit": row[:unit].presence, "data-precision": row[:precision],
          style: "--tool-ui-parameter-slider-pos: #{position(percent(row))}; --tool-ui-parameter-slider-cut-top: 0px; " \
                 "--tool-ui-parameter-slider-cut-bottom: 0px;",
          **stimulus_attributes_for(:row) }
      end

      def slider_for(row)
        Poetry::Ui::Slider::Component.new(name: row[:id].to_s, value: row[:value], min: row[:min], max: row[:max], step: row[:step],
                                          disabled: row[:disabled].present?, labelled_by: label_id(row), value_text: value_text(row),
                                          class: css(:control))
      end

      def label_id(row) = "#{instance_id}-#{row[:id].to_s.parameterize}-label"
      def instance_id = @instance_id ||= poetry_instance_id("tool-ui-parameter-slider")

      def fmt(number)
        number = number.round(4)
        number == number.to_i ? number.to_i.to_s : number.to_s
      end
    end
  end
end
