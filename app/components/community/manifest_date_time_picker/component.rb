# frozen_string_literal: true

module Community
  module ManifestDateTimePicker
    # A Calendly-style date and time picker: a month calendar whose
    # available dates are tinted, a searchable time zone popover with the
    # current time in each zone, and a column of time slots that slides in
    # beside the calendar once a date is picked. Picking a slot puts a Next
    # button beside it, which dispatches
    # community--manifest-date-time-picker:next with { date, time, timezone }.
    # On a phone the slots replace the calendar, with a way back.
    #
    # Adapted from manifest's date-time-picker (MIT, Copyright (c) 2026
    # MNFST, Inc), https://github.com/mnfst/manifest.
    #
    # @example Offer next week's openings
    #   <%= manifest_date_time_picker(title: "Select a Date & Time",
    #         available_dates: openings.map(&:date), available_time_slots: %w[9:00am 10:00am 2:30pm],
    #         timezone: "Eastern Time - US & Canada") %>
    class Component < Poetry::Core::Component
      helper :manifest_date_time_picker

      TIMEZONES = [
        { id: "pacific", name: "Pacific Time - US & Canada", iana: "America/Los_Angeles" },
        { id: "mountain", name: "Mountain Time - US & Canada", iana: "America/Denver" },
        { id: "central", name: "Central Time - US & Canada", iana: "America/Chicago" },
        { id: "eastern", name: "Eastern Time - US & Canada", iana: "America/New_York" },
        { id: "alaska", name: "Alaska Time", iana: "America/Anchorage" },
        { id: "arizona", name: "Arizona, Yukon Time", iana: "America/Phoenix" },
        { id: "newfoundland", name: "Newfoundland Time", iana: "America/St_Johns" },
        { id: "atlantic", name: "Atlantic Time - Canada", iana: "America/Halifax" },
        { id: "london", name: "London, Dublin, Edinburgh", iana: "Europe/London" },
        { id: "paris", name: "Paris, Berlin, Amsterdam", iana: "Europe/Paris" },
        { id: "athens", name: "Athens, Helsinki, Istanbul", iana: "Europe/Athens" },
        { id: "moscow", name: "Moscow, St. Petersburg", iana: "Europe/Moscow" },
        { id: "dubai", name: "Dubai, Abu Dhabi", iana: "Asia/Dubai" },
        { id: "karachi", name: "Karachi, Islamabad", iana: "Asia/Karachi" },
        { id: "dhaka", name: "Dhaka, Almaty", iana: "Asia/Dhaka" },
        { id: "bangkok", name: "Bangkok, Hanoi, Jakarta", iana: "Asia/Bangkok" },
        { id: "singapore", name: "Singapore, Hong Kong, Perth", iana: "Asia/Singapore" },
        { id: "tokyo", name: "Tokyo, Seoul, Osaka", iana: "Asia/Tokyo" },
        { id: "sydney", name: "Sydney, Melbourne, Brisbane", iana: "Australia/Sydney" },
        { id: "auckland", name: "Auckland, Wellington", iana: "Pacific/Auckland" }
      ].freeze

      WEEK_STARTS = { sunday: 0, monday: 1, saturday: 6 }.freeze
      DAYS = %w[SUN MON TUE WED THU FRI SAT].freeze
      CELLS = 42

      AGENT_RULES = [
        "available_dates: is a list of Dates (or ISO date strings); only those days can be picked.",
        "available_time_slots: is a list of strings such as \"11:30am\", offered for every available date.",
        "now: (a Time or ISO 8601 string) fixes today and the zones' clock times; without it they follow the clock.",
        "Next only dispatches community--manifest-date-time-picker:next with { date, time, timezone }; the host page books the slot."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-date-time-picker" do
            register
            value :month, from: :month_value
            value :available, from: :available_values
            value :selected, from: :selected_value
            value :time, from: :time_value
            value :offset, from: :week_offset
            value :zone, from: :zone_value
            value :now, from: :now_value, if: :fixed_now?
            action :pick_zone, on: "poetry:command:select"
          end
        end
        on :prev do
          controller :"community--manifest-date-time-picker" do
            action :prev_month, on: :click
          end
        end
        on :next_month do
          controller :"community--manifest-date-time-picker" do
            action :next_month, on: :click
          end
        end
        on :month_label do
          controller :"community--manifest-date-time-picker" do
            target :month_label
          end
        end
        on :day do
          controller :"community--manifest-date-time-picker" do
            target :day
            action :pick_date, on: :click
          end
        end
        on :zone_label do
          controller :"community--manifest-date-time-picker" do
            target :zone_label
          end
        end
        on :back do
          controller :"community--manifest-date-time-picker" do
            action :back, on: :click
          end
        end
        on :date_header do
          controller :"community--manifest-date-time-picker" do
            target :date_header
          end
        end
        on :slot do
          controller :"community--manifest-date-time-picker" do
            target :slot
            action :pick_time, on: :click
          end
        end
        on :proceed do
          controller :"community--manifest-date-time-picker" do
            target :proceed
            action :proceed, on: :click
          end
        end
      end

      option :title, :string, doc: "The heading over the picker."
      option :available_dates, ActiveModel::Type::Value.new, default: [], doc: "The days that can be picked: Dates or ISO date strings."
      option :available_time_slots, ActiveModel::Type::Value.new, default: [], doc: "The time slots offered for a picked day, such as \"11:30am\"."
      option :timezone, :string, doc: "The time zone shown first, by its name (\"Pacific Time - US & Canada\"); Eastern Time otherwise."
      option :show_title, :boolean, default: true, doc: "Shows the title."
      option :show_timezone, :boolean, default: true, doc: "Shows the time zone picker under the calendar."
      option :week_starts_on, :symbol, default: :sunday, doc: "The first day of the week: sunday, monday or saturday."
      option :selected_date, ActiveModel::Type::Value.new, doc: "The day picked on first render: a Date or ISO date string."
      option :selected_time, :string, doc: "The slot picked on first render; needs selected_date."
      option :month, ActiveModel::Type::Value.new, doc: "The month shown first (any day in it); the selected date's month, or this month."
      option :now, ActiveModel::Type::Value.new,
             doc: "The moment the picker treats as now (a Time or ISO 8601 string): today's dot and the zones' clock times; the clock otherwise."

      validates :week_starts_on, inclusion: { in: WEEK_STARTS.keys }

      part "manifest-date-time-picker", "The card holding the title, the calendar and the time slots"
      part "manifest-date-time-picker-calendar", "The month navigation, the day grid and the time zone picker"
      part "manifest-date-time-picker-day", "One day of the grid | states: data-kind=outside|unavailable|available|selected"
      part "manifest-date-time-picker-timezone", "The time zone label and its searchable popover"
      part "manifest-date-time-picker-slots", "The time slot column, revealed once a date is picked"
      part "manifest-date-time-picker-slot", "One time slot, aria-pressed when picked"

      private

      def heading? = show_title && title.present?
      def week_offset = WEEK_STARTS.fetch(week_starts_on)
      def day_names = DAYS.rotate(week_offset)

      def to_date(value)
        return if value.blank?
        return value.to_date if value.respond_to?(:to_date) && !value.is_a?(String)

        Date.iso8601(value.to_s)
      rescue ArgumentError
        nil
      end

      def available = @available ||= Array(available_dates).filter_map { to_date(_1) }.uniq.sort
      def available_values = available.map(&:iso8601)
      def picked_date = @picked_date ||= to_date(selected_date)
      def selected_value = picked_date&.iso8601.to_s
      def slots = Array(available_time_slots).map(&:to_s).reject(&:blank?)
      def picked_time = picked_date && slots.include?(selected_time.to_s) ? selected_time.to_s : nil
      def time_value = picked_time.to_s
      def has_date = picked_date.present?

      def shown_month = @shown_month ||= (to_date(month) || picked_date || today).beginning_of_month
      def month_value = shown_month.strftime("%Y-%m")
      def month_label = shown_month.strftime("%B %Y")

      def leading = (shown_month.wday - week_offset) % 7
      def used_cells = ((leading + shown_month.end_of_month.day) / 7.0).ceil * 7

      def cells
        start = shown_month - leading
        Array.new(CELLS) { |index| start + index }
      end

      def kind(date)
        return "outside" unless date.month == shown_month.month
        return "selected" if date == picked_date
        available.include?(date) ? "available" : "unavailable"
      end

      def today?(date) = date == today

      def reference_time
        @reference_time ||= if now.blank? then Time.current
        elsif now.respond_to?(:in_time_zone) && !now.is_a?(String) then now.in_time_zone
        else Time.zone.parse(now.to_s) || Time.current
        end
      end

      def today = fixed_now? ? reference_time.to_date : Date.current
      def fixed_now? = now.present?
      def now_value = (reference_time.to_f * 1000).to_i

      def date_header = picked_date ? picked_date.strftime("%A, %B %-d") : ""

      def zone = @zone ||= TIMEZONES.find { _1[:name] == timezone } || TIMEZONES[3]
      def zone_value = zone[:iana]
      def zone_label = "#{zone[:name]} (#{time_in(zone[:iana])})"

      def time_in(iana)
        reference_time.in_time_zone(iana).strftime("%-l:%M %P")
      rescue ArgumentError, TZInfo::InvalidTimezoneIdentifier
        ""
      end
    end
  end
end
