# frozen_string_literal: true

module Community
  module ManifestDateTimePicker
    class Preview < Poetry::Core::Preview::Base
      SLOTS = %w[9:00am 10:00am 11:30am 1:00pm 2:30pm 4:00pm].freeze

      def default
        render_component(title: "Select a Date & Time", available_dates: openings, available_time_slots: SLOTS,
                         timezone: "Eastern Time - US & Canada")
      end

      def picked
        render_component(title: "Select a Date & Time", available_dates: openings, available_time_slots: SLOTS,
                         selected_date: openings.first, selected_time: "11:30am", week_starts_on: :monday)
      end

      private

      def openings
        month = Date.current.beginning_of_month
        (1..28).step(2).map { month + _1 - 1 }.reject { _1.saturday? || _1.sunday? }
      end
    end
  end
end
