# frozen_string_literal: true

module Community
  module AstryxComponentTimer
    # An elapsed duration for active work, as a semantic <time> in the
    # Text item's type scale (supporting, in the secondary colour, with
    # tabular figures, by default). time_format: :elapsed writes compact
    # units ("34s", "2m 08s", "1h 02m": seconds below an hour, then by the
    # minute); :clock writes a stopwatch ("2:08", "1:02:36"). The time's
    # datetime is the duration in ISO 8601 ("PT128S"), floored to the minute
    # from an hour on in the elapsed format.
    #
    # The server writes the finished text from start_time: and now:. With
    # live: true a small Stimulus controller keeps it moving from the
    # browser's clock with one timeout set to the next change, never an
    # interval, and writes the text in the page's language. A missing
    # start_time: counts from the moment the controller connects.
    #
    # Adapted from Astryx's Timer (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Timer/
    # Timer.tsx and utils/timeFormat.ts (formatElapsedDuration) at v0.7.22.
    # The original's format prop is time_format: here (format would shadow
    # Kernel#format).
    #
    # @example A job's elapsed time, a stopwatch, and a time inside a sentence
    #   <%= astryx_component_timer(start_time: job.started_at) %>
    #   <%= astryx_component_timer(start_time: job.started_at, time_format: :clock, type: :body, color: :primary) %>
    #   <%= astryx_component_text(type: :body, color: :primary) { safe_join([ "Processing for ", astryx_component_timer(start_time: job.started_at, type: :inherit, color: :inherit) ]) } %>
    class Component < Poetry::Core::Component
      helper :astryx_component_timer

      TEXT = Community::AstryxComponentText::Component

      FORMATS = %i[elapsed clock].freeze
      TYPES = TEXT::TYPES
      SIZES = TEXT::SIZES
      COLORS = TEXT::COLORS
      WEIGHTS = TEXT::WEIGHTS

      AGENT_RULES = [
        "time_format: (never format:) is :elapsed (the default) or :clock.",
        "Pass now: in a demo or a test so the server's text is the same on every render; live: false stops the browser's clock.",
        "Inside running text pass type: :inherit and color: :inherit."
      ].freeze

      use_stimulus do
        on :live do
          controller :"community--astryx-component-timer" do
            register
            value :start, from: :start_milliseconds
            value :format, from: :time_format_name
          end
        end
      end

      option :start_time, ActiveModel::Type::Value.new, doc: "When the work began: a Time or epoch milliseconds. Blank counts from the moment the page connects."
      option :time_format, :symbol, default: :elapsed, doc: "elapsed (\"2m 08s\") or clock (\"2:08\")."
      option :type, :symbol, default: :supporting, doc: "The Text type: body, large, label, supporting, code, display_1-3 or inherit."
      option :size, :symbol, doc: "A size of the Text scale over the type's."
      option :color, :symbol, default: :secondary, doc: "The colour role: primary, secondary, disabled, placeholder, accent or inherit."
      option :weight, :symbol, doc: "A weight over the type's: normal, medium, semibold, bold."
      option :now, ActiveModel::Type::Value.new, doc: "The instant the server's text is reckoned against (a Time or epoch milliseconds); the time of the render when blank."
      option :live, :boolean, default: true, doc: "Keeps the text moving from the browser's clock."

      validates :time_format, inclusion: { in: FORMATS }
      validates :type, inclusion: { in: TYPES }
      validates :size, inclusion: { in: SIZES }, allow_nil: true
      validates :color, inclusion: { in: COLORS }
      validates :weight, inclusion: { in: WEIGHTS }, allow_nil: true

      part "astryx-component-timer", "The <time> element, which carries the Text item's class and data attributes",
           states: {
             "data-type" => { condition: "always - the Text type", values: TYPES.map { _1.to_s.dasherize } },
             "data-color" => { condition: "always - the colour role", values: COLORS.map(&:to_s) },
             "data-format" => { condition: "always - the format", values: FORMATS.map(&:to_s) }
           }

      # The <time>, with the controller's wiring when it is live.
      # @api private
      def call
        attrs = root_attributes
        attrs = Poetry::Core::HTML::Attributes.merged(attrs, stimulus_attributes_for(:live)) if live
        element_tag(:time, text, **attrs.symbolize_keys, datetime: iso_duration)
      end

      # The root's attributes: the Text item's, and the format.
      def root_attributes
        attrs = { "data-type" => type.to_s.dasherize, "data-color" => color.to_s, "data-display" => "inline",
                  "data-tabular-numbers" => "", "data-format" => time_format.to_s }
        attrs["data-size"] = size.to_s if size
        attrs["data-weight"] = weight.to_s if weight
        super(attrs)
      end

      private

      # --- the clocks ---

      def reference_now = @reference_now ||= milliseconds(now) || (Time.current.to_r * 1000).round

      def started_at = @started_at ||= milliseconds(start_time)

      # A Time or epoch milliseconds, as milliseconds; nil for blank.
      def milliseconds(value)
        case value
        when nil, "" then nil
        when Numeric then value.round
        when String then Float(value, exception: false)&.round
        else (value.to_time.to_r * 1000).round
        end
      end

      # Whole seconds elapsed; a start in the future reads 0.
      def elapsed_seconds
        @elapsed_seconds ||= started_at ? [ (reference_now - started_at) / 1000, 0 ].max : 0
      end

      # The controller's values.
      def start_milliseconds = started_at.to_s

      def time_format_name = time_format.to_s

      # --- the words ---

      def iso_duration = "PT#{represented_seconds}S"

      def represented_seconds
        total_minutes = elapsed_seconds / 60
        time_format == :elapsed && total_minutes >= 60 ? total_minutes * 60 : elapsed_seconds
      end

      def text = time_format == :clock ? clock_text : elapsed_text

      def clock_text
        hours, rest = elapsed_seconds.divmod(3600)
        minutes, seconds = rest.divmod(60)
        hours.positive? ? format("%d:%02d:%02d", hours, minutes, seconds) : format("%d:%02d", minutes, seconds)
      end

      def elapsed_text
        return "#{elapsed_seconds}s" if elapsed_seconds < 60

        total_minutes = elapsed_seconds / 60
        return format("%dm %02ds", total_minutes, elapsed_seconds % 60) if total_minutes < 60

        format("%dh %02dm", total_minutes / 60, total_minutes % 60)
      end
    end
  end
end
