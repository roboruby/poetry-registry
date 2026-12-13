# frozen_string_literal: true

module Community
  module KiboUiCalendar
    # A month board of dated features: a date row with a month picker, a
    # year picker and previous and next arrows, then the weekday names and
    # the month's weeks as square cells, the days of the months either side
    # filling the first and last weeks on the secondary fill. Each day lists
    # the features that end on it: up to three, each a dot in its status
    # colour and its name, then "+N more".
    #
    # The server renders the month shown. The pickers are Poetry's Combobox
    # and the arrows Poetry's Button; the controller redraws the weeks in
    # the browser from the features it is given (the cells are cloned from
    # templates rendered here) and dispatches
    # community--kibo-ui-calendar:change with { month, year }.
    #
    # Adapted from Kibo UI's calendar (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The React version
    # composes context-driven parts (provider, date row, pickers,
    # pagination, header, body, items); this one renders them from options.
    #
    # @example A roadmap's features by the day they end
    #   <%= kibo_ui_calendar(features: @features.map { |feature|
    #         { id: feature.id, name: feature.name, start_at: feature.starts_on, end_at: feature.ends_on,
    #           status: { name: feature.status.name, color: feature.status.color } }
    #       }, month: 12, year: 2026) %>
    # @example The weeks alone, from Monday
    #   <%= kibo_ui_calendar(features: features, date_picker: false, pagination: false, start_day: 1) %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_calendar

      IDENTIFIER = "community--kibo-ui-calendar"
      # A day lists this many features, then "+N more".
      SHOWN = 3

      # One feature: its end day places it; the status names and colours its dot.
      Feature = Data.define(:id, :name, :start_at, :end_at, :status, :color)
      # One cell: its day of the month, its date, whether it belongs to the
      # month before or after, and the features that end on it.
      Day = Data.define(:number, :date, :outside, :features)

      # The words a host can translate under community.kibo_ui_calendar.
      WORDS = {
        month: "Month", year: "Year", select_month: "Select month", select_year: "Select year",
        search_month: "Search month", search_year: "Search year", no_month: "No month found",
        no_year: "No year found", previous: "Previous month", next: "Next month",
        more: "+%{count} more", title: "%{month} %{year}"
      }.freeze

      AGENT_RULES = [
        "features: is an array of { id:, name:, start_at:, end_at:, status: { name:, color: } } hashes; each shows " \
        "on the day it ends (end_at:), at most three a day, then \"+N more\".",
        "month: runs 1 to 12. The arrows and pickers move the month in the browser and dispatch " \
        "community--kibo-ui-calendar:change with { month, year }; nothing posts.",
        "A status colour is the host's data (#6B7280, oklch(...)): it paints the dot as an inline background colour."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :month, from: :shown_month
            value :year, from: :shown_year
            value :start_day
            value :features, from: :features_json
            value :month_names, from: :month_names_json
            value :words, from: :words_json
            action :pick, on: "poetry:combobox:change"
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :month_picker do
          controller(IDENTIFIER.to_sym) { target :month_picker }
        end
        on :year_picker do
          controller(IDENTIFIER.to_sym) { target :year_picker }
        end
        on :previous do
          controller(IDENTIFIER.to_sym) { action :previous, on: :click }
        end
        on :next do
          controller(IDENTIFIER.to_sym) { action :next, on: :click }
        end
        on :grid do
          controller(IDENTIFIER.to_sym) { target :grid }
        end
        on :body do
          controller(IDENTIFIER.to_sym) { target :body }
        end
        on :prototypes do
          controller(IDENTIFIER.to_sym) { target :prototypes }
        end
      end

      option :features, ActiveModel::Type::Value.new, default: [].freeze,
                                                      doc: "The features: { id:, name:, start_at:, end_at:, " \
                                                           "status: { name:, color: } } hashes."
      option :month, :integer, doc: "The month shown, 1 (January) to 12; the current month when blank."
      option :year, :integer, doc: "The year shown; the current year when blank."
      option :start_day, :integer, default: 0, doc: "The first day of each week: 0 is Sunday, 1 Monday."
      option :locale, :string, doc: "The locale of the month and weekday names (I18n's date.month_names and " \
                                    "date.abbr_day_names); I18n.locale when blank or not available."
      option :start_year, :integer, doc: "The year picker's first year; the earliest of the year shown and the " \
                                         "features' years when blank."
      option :end_year, :integer, doc: "The year picker's last year; the latest of the year shown and the " \
                                       "features' end years when blank."
      option :date_picker, :boolean, default: true, doc: "Renders the month and year pickers."
      option :pagination, :boolean, default: true, doc: "Renders the previous and next month arrows."

      validates :month, inclusion: { in: 1..12 }, allow_nil: true
      validates :start_day, inclusion: { in: 0..6 }
      validate :years_in_order

      part "kibo-ui-calendar", "The root column: the date row over the grid"
      part "kibo-ui-calendar-date", "The row holding the pickers and the arrows"
      part "kibo-ui-calendar-pickers", "The month and year pickers, each Poetry's Combobox"
      part "kibo-ui-calendar-pagination", "The previous and next month arrows, each Poetry's Button"
      part "kibo-ui-calendar-previous", "The previous month arrow"
      part "kibo-ui-calendar-next", "The next month arrow"
      part "kibo-ui-calendar-grid", "The table of the month: the weekday row over the weeks, named by the month"
      part "kibo-ui-calendar-header", "The weekday row"
      part "kibo-ui-calendar-body", "The weeks; the controller redraws them when the month changes"
      part "kibo-ui-calendar-week", "One week, seven cells"
      part "kibo-ui-calendar-day", "One day's cell",
           states: { "data-outside" => "the day belongs to the month before or after: the secondary fill" }
      part "kibo-ui-calendar-day-number", "The day of the month"
      part "kibo-ui-calendar-features", "The features that end on the day, up to three"
      part "kibo-ui-calendar-item", "One feature: its status dot and its name"
      part "kibo-ui-calendar-item-status", "The dot in the feature's status colour, named by the status"
      part "kibo-ui-calendar-item-name", "The feature's name, cut short where it does not fit"
      part "kibo-ui-calendar-more", "\"+N more\" under a day with more than three features"

      # The features read from the option; one with no end day (or one that
      # does not read as a date) is left off the board.
      #
      # @return [Array<Feature>]
      def feature_list
        @feature_list ||= Array(features).filter_map do |feature|
          feature = feature.to_h.with_indifferent_access
          end_at = to_date(feature[:end_at]) or next
          status = (feature[:status] || {}).to_h.with_indifferent_access
          Feature.new(id: feature[:id].to_s, name: feature[:name].to_s, start_at: to_date(feature[:start_at]),
                      end_at:, status: status[:name].to_s, color: safe_color(status[:color]))
        end
      end

      # The month shown, 1 to 12.
      def shown_month = month || today.month

      # The year shown.
      def shown_year = year || today.year

      private

      def today = @today ||= Date.current

      # The shown month's days in weeks of seven: the last days of the month
      # before, the month, then the first days of the month after.
      def weeks
        @weeks ||= begin
          first = Date.new(shown_year, shown_month, 1)
          last = first.next_month - 1
          lead = (first.wday - start_day) % 7
          days = ((first - lead)...first).map { outside_day(it) }
          days += (first..last).map { Day.new(number: it.day, date: it, outside: false, features: ending_on(it)) }
          days += ((last + 1)..(last + ((-days.size) % 7))).map { outside_day(it) }
          days.each_slice(7).to_a
        end
      end

      def outside_day(date) = Day.new(number: date.day, date:, outside: true, features: [])

      def ending_on(date) = by_end_date.fetch(date, [])

      def by_end_date = @by_end_date ||= feature_list.group_by(&:end_at)

      def first_year
        start_year || [ shown_year, *feature_list.filter_map { it.start_at&.year }, *feature_list.map { it.end_at.year } ].min
      end

      def last_year = end_year || [ shown_year, *feature_list.map { it.end_at.year } ].max

      def month_names = @month_names ||= Array(I18n.t("date.month_names", locale: names_locale, default: Date::MONTHNAMES)).compact

      def weekday_names
        Array(I18n.t("date.abbr_day_names", locale: names_locale, default: Date::ABBR_DAYNAMES)).rotate(start_day)
      end

      # The locale given when I18n has it (or its language), else I18n's own.
      def names_locale
        @names_locale ||= begin
          available = I18n.available_locales.map(&:to_s)
          [ locale.to_s, locale.to_s.split(/[-_]/).first ].find { available.include?(it) }&.to_sym || I18n.locale
        end
      end

      def features_json
        feature_list.map { { id: it.id, name: it.name, end: it.end_at.iso8601, status: it.status, color: it.color } }.to_json
      end

      def month_names_json = month_names.to_json

      def words_json = { more: say(:more), title: say(:title) }.to_json

      def say(key) = t("community.kibo_ui_calendar.#{key}", default: WORDS.fetch(key))

      # The table's name: the month and the year shown.
      def title
        say(:title).gsub("%{month}") { month_names[shown_month - 1].to_s }.gsub("%{year}") { shown_year.to_s }
      end

      def grid_attributes
        { "role" => "table", "aria-label" => title, "data-slot" => "kibo-ui-calendar-grid" }.merge(stimulus_attributes_for(:grid))
      end

      def body_attributes
        { "role" => "rowgroup", "data-slot" => "kibo-ui-calendar-body" }.merge(stimulus_attributes_for(:body))
      end

      def month_picker
        picker(:month, shown_month, month_names.each_with_index.map { |name, index| [ index + 1, name ] })
      end

      def year_picker = picker(:year, shown_year, (first_year..last_year).map { [ it, it ] })

      # A picker: Poetry's Combobox over its entries, the shown one checked.
      def picker(kind, value, entries)
        combobox = Poetry::Ui::Combobox::Component.new(
          { value: value.to_s, width: css(:picker_width), class: css(:picker), "aria-label": say(kind),
            placeholder: say(:"select_#{kind}"), search_placeholder: say(:"search_#{kind}") }
            .merge(stimulus_attributes_for(:"#{kind}_picker"))
        )
        render(combobox) do |box|
          box.with_empty { say(:"no_#{kind}") }
          entries.each { |entry, label| box.with_item(value: entry.to_s, class: css(:option)) { label.to_s } }
        end
      end

      # The previous or next month arrow: a ghost icon button with a name.
      def arrow(direction)
        button = Poetry::Ui::Button::Component.new(
          { variant: :ghost, size: :icon, label: say(direction), "data-slot" => "kibo-ui-calendar-#{direction}" }
            .merge(stimulus_attributes_for(direction))
        )
        icon = direction == :previous ? :"chevron-left" : :"chevron-right"
        render(button) { render(Poetry::Ui::Icon::Component.new(name: icon)) }
      end

      # One cell. A day outside the month shows its number only, hidden from
      # assistive technology; a day of the month lists its features.
      def day_cell(day, prototype: nil)
        attributes = { "role" => "cell", "data-slot" => "kibo-ui-calendar-day", "class" => css(:cell),
                       "data-outside" => ("" if day.outside), "data-date" => (day.date&.iso8601 unless day.outside),
                       "data-kibo-ui-calendar-prototype" => prototype }.compact
        element_tag(:div, **attributes) do
          if day.outside
            element_tag(:div, class: css(:outside), "aria-hidden": "true") { day_number(day) }
          else
            element_tag(:div, class: css(:day)) { safe_join([ day_number(day), day_features(day), more(day) ].compact) }
          end
        end
      end

      def day_number(day) = element_tag(:span, day.number.to_s, "data-slot" => "kibo-ui-calendar-day-number")

      def day_features(day)
        element_tag(:div, "data-slot" => "kibo-ui-calendar-features") do
          safe_join(day.features.first(SHOWN).map { feature_item(it) })
        end
      end

      def more(day)
        extra = day.features.size - SHOWN
        return unless extra.positive?

        element_tag(:span, say(:more).gsub("%{count}") { extra.to_s }, "data-slot" => "kibo-ui-calendar-more", class: css(:more))
      end

      # One feature: the dot in its status colour (named by the status) and its name.
      def feature_item(feature, prototype: nil)
        attributes = { "data-slot" => "kibo-ui-calendar-item", "class" => css(:item), "data-id" => feature&.id,
                       "data-kibo-ui-calendar-prototype" => prototype }.compact
        element_tag(:div, **attributes) do
          safe_join([ status_dot(feature),
                      element_tag(:span, feature&.name.to_s, "data-slot" => "kibo-ui-calendar-item-name", class: css(:name)) ])
        end
      end

      def status_dot(feature)
        attributes = { "data-slot" => "kibo-ui-calendar-item-status", "class" => css(:dot) }
        attributes["style"] = "background-color: #{feature.color}" if feature&.color
        if feature&.status.present?
          attributes.merge!("role" => "img", "aria-label" => feature.status)
        else
          attributes["aria-hidden"] = "true"
        end
        element_tag(:span, "", **attributes)
      end

      # The cells, the feature and "+N more" the controller clones to redraw
      # the weeks, so they wear the same markup as the server's.
      def prototypes
        blank = Day.new(number: "", date: nil, outside: false, features: [])
        element_tag(:template, **stimulus_attributes_for(:prototypes)) do
          safe_join([
            element_tag(:div, "", "role" => "row", "data-slot" => "kibo-ui-calendar-week", "class" => css(:week),
                                  "data-kibo-ui-calendar-prototype" => "week"),
            day_cell(blank, prototype: "day"),
            day_cell(blank.with(outside: true), prototype: "outside"),
            feature_item(nil, prototype: "item"),
            element_tag(:span, "", "data-slot" => "kibo-ui-calendar-more", "class" => css(:more),
                                   "data-kibo-ui-calendar-prototype" => "more")
          ])
        end
      end

      def to_date(value)
        return if value.blank?
        return value if value.instance_of?(Date)

        value.respond_to?(:to_date) ? value.to_date : Date.parse(value.to_s)
      rescue Date::Error
        nil
      end

      # A colour from the host's data, kept only when it cannot end the
      # declaration it is written into.
      def safe_color(value)
        color = value.to_s.strip
        color if color.match?(/\A[#\w(),.%\s\/+-]+\z/)
      end

      def years_in_order
        errors.add(:end_year, "is before start_year (#{start_year})") if start_year && end_year && end_year < start_year
      end
    end
  end
end
