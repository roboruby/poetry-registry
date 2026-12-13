# frozen_string_literal: true

module Community
  module LiquidGlassDateReel
    # A date and time picker of reels that turn like a drum, side by side,
    # with one flat band across them that holds the chosen entry of each.
    # Flick a reel and it glides on and lands on an entry; drag it past its
    # first or last entry and it stretches and comes back; a tap above or
    # below the band turns that entry in, and the mouse wheel turns it too.
    # The month, the day, the hour and the minute go round; the year and
    # AM/PM end. The band is a flat fill, not glass: nothing of the page is
    # drawn behind the reels.
    #
    # Every reel is a segment of Poetry's segmented field (a DateTimeField,
    # a DateField with mode: :date, a TimeField with mode: :time), laid
    # over its reel: the keyboard, typed digits, the form value, a Field's
    # label and the ARIA (a group of spinbuttons) are Poetry's, and the
    # item's controller turns the reels to what the segments hold. The
    # server renders the reels at rest on the value, with the field's
    # native input carrying it, so the picker reads before any script runs.
    #
    # Adapted from Liquid Glass's GlassDateReel (MIT, Copyright (c) 2026
    # Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    # Its springs come from the engine of liquid-glass-liquid-glass.
    #
    # @example A date and a time, minutes in steps of five
    #   <%= liquid_glass_date_reel(name: "send_at", label: "Send at", value: "2026-12-10T09:00", minute_step: 5) %>
    # @example A date within two years
    #   <%= liquid_glass_date_reel(name: "starts_on", label: "Starts", mode: :date, min: "2026-01-01", max: "2027-12-31") %>
    # @example A time on a 24 hour clock
    #   <%= liquid_glass_date_reel(name: "opens_at", label: "Opens", mode: :time, hour_cycle: 24, minute_step: 15) %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_date_reel

      MODES = %i[datetime date time].freeze
      STEPS = [ 1, 5, 10, 15, 30 ].freeze
      CYCLES = [ 12, 24 ].freeze
      # The reels in the order the server lays them out (American English);
      # the controller puts them in the order of the segments it is given.
      TYPES = {
        datetime: %w[month day year hour minute dayPeriod],
        date: %w[month day year],
        time: %w[hour minute dayPeriod]
      }.freeze
      # Poetry's field for each mode.
      FIELDS = {
        datetime: Poetry::Ui::DateTimeField::Component,
        date: Poetry::Ui::DateField::Component,
        time: Poetry::Ui::TimeField::Component
      }.freeze
      # Rows drawn on each side of the band (past 4 a row has turned away).
      SIDE = 5
      # At most this many entries measure a reel's width.
      MEASURED = 400

      AGENT_RULES = [
        "The value is ISO, as the mode's native input takes it: 2026-12-10T09:00, 2026-12-10 (mode: :date) " \
        "or 09:00 (mode: :time); params[name] carries it.",
        "Name it with label: or a Field's label (input_id: is the input's id); the reels are Poetry's segments.",
        "A button with commandfor: the picker's id, command: \"--set\" and value: an ISO string sets it from " \
        "the page; the reels turn to it.",
        "It is not glass: the band is a flat fill, so it needs nothing behind it."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--liquid-glass-date-reel" do
            register
            value :mode, from: :mode_name
            value :locale, if: -> { locale.present? }
            value :minute_step, from: :step
            value :year_min, from: :first_year
            value :year_max, from: :last_year
            value :intro
            value :invalid, true, if: :invalid
            action :command, on: :command
          end
        end
        on :reel do
          controller(:"community--liquid-glass-date-reel") { target :reel }
        end
      end

      style :mode, default: :datetime, required: true, variants: MODES,
                   doc: ":datetime (the date and the time), :date or :time: which reels it has."
      option :name, :string, required: true,
                             doc: "The form field name; the ISO value posts under it, with or without JavaScript."
      option :value, ActiveModel::Type::Value.new,
             doc: "The value, ISO for the mode (\"2026-12-10T09:00\", \"2026-12-10\" or \"09:00\") or a Date or " \
                  "Time; left out, the reels start at now, on the minute step."
      option :min, ActiveModel::Type::Value.new,
             doc: "The earliest value (ISO, a Date or a Time): outside it the band's text turns red. Also where " \
                  "the year reel begins (100 years back when unset)."
      option :max, ActiveModel::Type::Value.new,
             doc: "The latest value: outside it the band's text turns red. Also where the year reel ends (20 " \
                  "years ahead when unset)."
      option :minute_step, :integer, default: 1,
                                     doc: "Minutes between two entries of the minute reel: 1, 5, 10, 15 or 30."
      option :hour_cycle, :integer,
             doc: "12 or 24: the clock. Unset, the page's language decides (the server draws 12 hours)."
      option :locale, :string,
             doc: "The order of the reels, the month names and AM/PM; the page's language when unset."
      option :intro, :boolean, default: true,
                               doc: "The reels turn in one after another the first time the picker is seen."
      option :disabled, :boolean, default: false, doc: "Faded, and neither the reels nor the keys move it."
      option :readonly, :boolean, default: false, doc: "The value shows and takes focus, but cannot be changed."
      option :required, :boolean, default: false, doc: "Marks the native input required."
      option :label, :string, doc: "The accessible name of the group of reels, when no Field labels it."
      option :input_id, :string, doc: "The native input's id: the target of a Field's label (id: is the picker's)."
      option :described_by, :string, doc: "Ids for aria-describedby (a hint or an error)."
      option :invalid, :boolean, default: false, doc: "Marks it invalid: the band's text turns red."

      validates :minute_step, inclusion: { in: STEPS }
      validates :hour_cycle, inclusion: { in: CYCLES }, allow_nil: true

      part "liquid-glass-date-reel", "The picker: the reels side by side under one band",
           states: {
             "data-disabled" => { condition: "disabled: is set: faded, and nothing moves it" },
             "data-invalid" => { condition: "invalid: is set, or the value is outside min: and max:" },
             "data-dragging" => { condition: "a reel is held by the pointer" },
             "data-liquid-glass-date-reel-intro" => { condition: "waiting to turn in, with motion allowed" }
           }
      part "liquid-glass-date-reel-band", "The flat band across the reels, behind the entry each one holds"
      part "liquid-glass-date-reel-reels", "The row of reels, on the same columns as Poetry's segments"
      part "liquid-glass-date-reel-reel", "One reel (data-type: month, day, year, hour, minute or dayPeriod)"
      part "liquid-glass-date-reel-sizer", "Every entry of a reel, out of sight: it makes the reel as wide as " \
                                           "its widest entry"
      part "liquid-glass-date-reel-drum", "The reel's rows, faint, turned on the drum"
      part "liquid-glass-date-reel-lens", "The same rows, sharp, seen only through the band"
      part "liquid-glass-date-reel-row", "One row of a drum or a lens"

      # The root: the grid the reels and the segments share, its states.
      def root_attributes
        attrs = {}
        attrs["data-disabled"] = "" if disabled
        attrs["data-invalid"] = "" if invalid || out_of_range?
        super(attrs)
      end

      # The reels the server draws, in its order: [type, what it holds, hidden]
      # (AM/PM is drawn hidden on a 24 hour clock, for a page whose language
      # turns out to use 12 hours).
      # @api private
      def reels
        TYPES.fetch(mode_name.to_sym).map do |type|
          [ type, spec_for(type), type == "dayPeriod" && twenty_four? ]
        end
      end

      # A reel's column, with its type.
      # @api private
      def reel_attributes(type, hidden)
        attrs = { "data-type" => type }
        attrs["hidden"] = "" if hidden
        element_attributes(:reel, attrs)
      end

      # A row of a drum or a lens, at its offset from the band (the item's
      # stylesheet lays it on the drum at rest; the controller draws it after).
      # @api private
      def row_attributes(offset, lens: false)
        element_attributes(:row, { "data-liquid-glass-date-reel-row" => offset.to_s, "class" => css(lens ? :lens_row : :row) })
      end

      # The rows of a drum or a lens, from 5 above the band to 5 below:
      # [the offset, its text].
      # @api private
      def rows(spec)
        (-SIDE..SIDE).map do |offset|
          index = spec[:at] + offset
          inside = spec[:cyclic] || index.between?(0, spec[:count] - 1)
          [ offset, inside ? spec[:labels].call(value_at(spec, index)) : "" ]
        end
      end

      # Every entry, which measures the reel's width.
      # @api private
      def measured(spec)
        Array.new([ spec[:count], MEASURED ].min) { |index| spec[:labels].call(spec[:min] + (index * spec[:step])) }
      end

      # Poetry's segmented field for the mode, laid over the reels.
      # @api private
      def field
        options = {
          name: name, value: iso_value, min: min.presence, max: max.presence, required: required,
          disabled: disabled, readonly: readonly, invalid: invalid, id: input_id.presence, label: label.presence,
          described_by: described_by.presence, locale: locale.presence, class: css(:field)
        }
        options[:hour_cycle] = twenty_four? ? "h23" : "h12" if hour_cycle && mode_name != "date"
        FIELDS.fetch(mode_name.to_sym).new(**options.compact)
      end

      private

      def mode_name = mode.to_s
      def step = mode_name == "date" ? 1 : minute_step
      def twenty_four? = hour_cycle.to_i == 24

      # The value's parts: year, month, day, hour (0 to 23) and minute.
      def parts
        @parts ||= begin
          given = parse(value)
          given || now_parts
        end
      end

      # The ISO value Poetry's field carries (now, on the step, when none was given).
      def iso_value
        @iso_value ||= begin
          year, month, day, hour, minute = parts
          date = format("%<y>04d-%<m>02d-%<d>02d", y: year, m: month, d: day)
          time = format("%<h>02d:%<m>02d", h: hour, m: minute)
          { "date" => date, "time" => time }.fetch(mode_name, "#{date}T#{time}")
        end
      end

      # The parts of a Date, a Time or an ISO string; nil when it is none of them.
      def parse(candidate)
        return if candidate.blank?
        return time_parts(candidate) if candidate.respond_to?(:hour)
        return [ candidate.year, candidate.month, candidate.day, 0, 0 ] if candidate.respond_to?(:year)

        text = candidate.to_s
        date = text.match(/(\d{4})-(\d{2})-(\d{2})/)
        time = text.match(/(?:T|\A)(\d{2}):(\d{2})/)
        return if date.nil? && time.nil?

        today = Date.current
        [ date ? date[1].to_i : today.year, date ? date[2].to_i : today.month, date ? date[3].to_i : today.day,
          time ? time[1].to_i : 0, time ? time[2].to_i : 0 ]
      end

      def time_parts(time) = [ time.year, time.month, time.day, time.hour, time.min ]

      # Now, on the minute step (the hour moves on when the step rounds up to 60).
      def now_parts
        rounded = Time.current.change(sec: 0)
        rounded += ((rounded.min.to_f / step).round * step - rounded.min).minutes
        time_parts(rounded)
      end

      # The years the year reel runs through.
      def first_year = year_of(min) || (Date.current.year - 100)
      def last_year = year_of(max) || (Date.current.year + 20)

      def year_of(candidate)
        return candidate.year if candidate.respond_to?(:year)

        year = candidate.to_s[0, 4].to_i
        year.positive? && candidate.to_s.match?(/\A\d{4}-/) ? year : nil
      end

      # Whether the value lies outside min: and max: (ISO strings of one mode sort as text).
      def out_of_range?
        low = bound(min)
        high = bound(max)
        (low && iso_value < low) || (high && iso_value > high) || false
      end

      def bound(candidate)
        return if candidate.blank?
        return candidate.to_s unless candidate.respond_to?(:year)

        year, month, day, hour, minute = parse(candidate)
        date = format("%<y>04d-%<m>02d-%<d>02d", y: year, m: month, d: day)
        time = format("%<h>02d:%<m>02d", h: hour, m: minute)
        { "date" => date, "time" => time }.fetch(mode_name, "#{date}T#{time}")
      end

      # What a reel holds: its first value, how many entries, the step between
      # two, whether it goes round, how an entry reads, and where the value is.
      def spec_for(type)
        year, month, day, hour, minute = parts
        spec = case type
        when "month" then { min: 1, count: 12, step: 1, cyclic: true, labels: ->(v) { Date::ABBR_MONTHNAMES[v] } }
        when "day" then { min: 1, count: Time.days_in_month(month, year), step: 1, cyclic: true, labels: :to_s.to_proc }
        when "year"
                 { min: first_year, count: last_year - first_year + 1, step: 1, cyclic: false, labels: :to_s.to_proc }
        when "hour"
                 if twenty_four?
                   { min: 0, count: 24, step: 1, cyclic: true, labels: ->(v) { format("%02d", v) } }
                 else
                   { min: 1, count: 12, step: 1, cyclic: true, labels: :to_s.to_proc }
                 end
        when "minute" then { min: 0, count: (59 / step) + 1, step: step, cyclic: true, labels: ->(v) { format("%02d", v) } }
        else { min: 0, count: 2, step: 1, cyclic: false, labels: ->(v) { v.zero? ? "AM" : "PM" } }
        end
        shown = { "month" => month, "day" => day, "year" => year, "minute" => minute, "dayPeriod" => hour < 12 ? 0 : 1,
                  "hour" => twenty_four? ? hour : ((hour % 12).zero? ? 12 : hour % 12) }.fetch(type)
        at = ((shown - spec[:min]).to_f / spec[:step]).round
        at = at.clamp(0, spec[:count] - 1) unless spec[:cyclic]
        spec.merge(at: at)
      end

      # The value of an entry (a reel that goes round wraps; one that ends holds at its end).
      def value_at(spec, index)
        position = spec[:cyclic] ? index % spec[:count] : index.clamp(0, spec[:count] - 1)
        spec[:min] + (position * spec[:step])
      end
    end
  end
end
