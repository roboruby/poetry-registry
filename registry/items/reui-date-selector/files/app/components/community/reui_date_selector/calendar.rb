# frozen_string_literal: true

module Community
  module ReuiDateSelector
    # Poetry's Calendar with month and weekday names of its own: the date
    # selector's i18n: names (the original's months, weekdays and
    # weekdaysShort), where Poetry's reads them from I18n alone. Everything
    # else is Poetry's Calendar: its template, its styles and its
    # controller, which takes the same names for its caption and day
    # labels as the month changes.
    #
    # Adapted from ReUI's date selector (MIT, Copyright (c) 2025 Keenthemes
    # Inc), https://github.com/keenthemes/reui, whose calendar formats its
    # caption and weekday headers from the selector's i18n.
    class Calendar < Poetry::Ui::Calendar::Component
      internal_component!

      option :month_names, ActiveModel::Type::Value.new, doc: "The twelve month names, January first."
      option :day_names, ActiveModel::Type::Value.new, doc: "The seven day names, Sunday first."
      option :weekday_labels, ActiveModel::Type::Value.new,
             doc: "The seven weekday column labels, Sunday first (\"Su\", \"Mo\")."

      private

      def month_names_list = month_names.presence || super
      def day_names_list = day_names.presence || super

      def weekday_headers
        return super if weekday_labels.blank?

        weekday_labels.rotate(week_start).zip(day_names_list.rotate(week_start))
      end
    end
  end
end
