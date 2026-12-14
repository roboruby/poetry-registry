# frozen_string_literal: true

module Community
  module ReuiDateSelector
    # A date selector for filters: an operator (is, before, after, between)
    # over a period (a day, a month, a quarter, a half-year or a year, or a
    # range of them). The day view is two of Poetry's Calendars side by side
    # (one below the md breakpoint), turned together by the arrows beside
    # the period tabs and a Today button that shows while another month is
    # shown; months, quarters and half-years are grids of buttons under each
    # year, and years a list, in a scroll area. Under "between" a first pick
    # starts the range and a second ends it (an earlier one swaps the ends),
    # and in the day view the range follows the pointer until it ends. An
    # input above shows the value as text ("05/10/2025", "Q2 2025 - Q1
    # 2026"); with input_hint: a person can type into it: a year ("2025"), a
    # quarter ("Q4", "Q1 2025") or a day in day_format: or day_formats:.
    #
    # value: is a plain hash (see Value): { period:, operator:, start_date:,
    # end_date:, year:, month:, quarter:, half_year:, range_start:,
    # range_end: }. Every person's change dispatches
    # community--reui-date-selector:change with { value } in that shape
    # (snake_case keys, ISO dates), and with name: hidden inputs carry it
    # (name[period], name[start_date], name[range_start][year] and so on).
    # With apply: true the picks are a draft: a button's command "--apply"
    # (commandfor: the selector's id) commits it and dispatches change,
    # "--cancel" puts the committed value back, and either closes the
    # Popover or Dialog the selector sits in; closing it any other way puts
    # the committed value back too. "--clear" empties the selection. An
    # element naming the selector (data-reui-date-selector-for: its id)
    # shows the committed value as text, or its
    # data-reui-date-selector-empty text when there is none, or as JSON with
    # data-reui-date-selector-show="json". A value written by a script or a
    # morph repaints with no event.
    #
    # Labels come from t("community.reui_date_selector.*") with the
    # original's English defaults, month and weekday names from I18n's
    # date.* names, and i18n: overrides any of them (the original's
    # DateSelectorI18nConfig, snake_case). format_value is the original's
    # formatDateValue, for a trigger's text.
    #
    # Adapted from ReUI's date selector (MIT, Copyright (c) 2025 Keenthemes
    # Inc), https://github.com/keenthemes/reui. Its onChange is the change
    # event, its dayDateFormat a strftime day_format:, its weekStartsOn
    # week_start:, and the page code its examples write round it (Apply,
    # Cancel, the trigger's text) is the apply: draft, the commands and the
    # readout. The original reads the clock for today; today: pins it.
    #
    # @example A due date filter that takes typed dates
    #   <%= reui_date_selector(label: "Due date", input_hint: "Try: 2025, Q4, 05/10/2025", name: "filter[due]") %>
    # @example In a popover with Cancel and Apply, the trigger showing the value
    #   <%= poetry_popover(label: "Due date", content_class: "w-auto p-0") do |popover| %>
    #     <% popover.with_trigger(variant: :outline, class: "w-56 justify-start") do %>
    #       <%= poetry_icon(name: :calendar) %>
    #       <span data-reui-date-selector-for="due" data-reui-date-selector-empty="Select a date">Select a date</span>
    #     <% end %>
    #     <div class="p-3"><%= reui_date_selector(id: "due", apply: true, label: "Due date") %></div>
    #     <div class="flex justify-end gap-2 p-3 pt-0">
    #       <%= poetry_button(variant: :outline, command: "--cancel", commandfor: "due") { "Cancel" } %>
    #       <%= poetry_button(command: "--apply", commandfor: "due") { "Apply" } %>
    #     </div>
    #   <% end %>
    # @example The text of a saved value, in French with days first
    #   <%= Community::ReuiDateSelector::Component.format_value(@filter, day_format: "%d/%m/%Y",
    #         i18n: { months_short: %w[Jan Fév Mar Avr Mai Juin Juil Aoû Sep Oct Nov Déc] }) %>
    class Component < Poetry::Core::Component
      helper :reui_date_selector

      IDENTIFIER = :"community--reui-date-selector"
      PERIODS = Value::PERIODS
      OPERATORS = Value::OPERATORS
      # The fields a period's grid picks, and its columns.
      GRIDS = { "month" => [ "month", "months_short", 3 ], "quarter" => [ "quarter", "quarters", 4 ],
                "half-year" => [ "half_year", "half_years", 2 ] }.freeze
      # The original's DEFAULT_DATE_SELECTOR_I18N, snake_case. Month and
      # weekday names are read from I18n first; these are their fallbacks.
      DEFAULT_I18N = {
        select_date: "Select date", apply: "Apply", cancel: "Cancel", clear: "Clear", today: "Today",
        filter_types: { is: "is", before: "before", after: "after", between: "between" },
        period_types: { day: "Day", month: "Month", quarter: "Quarter", half_year: "Half-year", year: "Year" },
        months: %w[January February March April May June July August September October November December],
        months_short: %w[Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec],
        quarters: %w[Q1 Q2 Q3 Q4], half_years: %w[H1 H2],
        weekdays: %w[Sunday Monday Tuesday Wednesday Thursday Friday Saturday],
        weekdays_short: %w[Su Mo Tu We Th Fr Sa],
        placeholder: "Select date...", range_placeholder: "Select date range...",
        operator_label: "Operator", period_label: "Period", previous_month: "Previous month", next_month: "Next month"
      }.freeze
      # The names I18n's date.* keys give, by i18n: key, and how each is read.
      DATE_NAMES = { months: [ "date.month_names", :drop ], months_short: [ "date.abbr_month_names", :drop ],
                     weekdays: [ "date.day_names", :keep ], weekdays_short: [ "date.abbr_day_names", :two ] }.freeze
      # The hidden inputs name: writes, by their place in the value.
      FIELDS = %w[period operator start_date end_date year month quarter half_year
                  range_start.year range_start.value range_end.year range_end.value].freeze

      AGENT_RULES = [
        "value: is a plain hash { period:, operator:, start_date:, end_date:, year:, month:, quarter:, half_year:, " \
        "range_start: { year:, value: }, range_end: { year:, value: } }; month, quarter and half_year count from 0.",
        "Listen for community--reui-date-selector:change (detail { value }); give it name: to post the value " \
        "from hidden inputs (name[period], name[start_date], name[range_start][year]).",
        "In a popover or dialog with Cancel and Apply, pass apply: true and an id:, and give the buttons " \
        "command: \"--cancel\" or \"--apply\" with commandfor: that id; an element with " \
        "data-reui-date-selector-for: that id shows the applied value.",
        "Pass today: in tests and demos: the day view and the Today button read it.",
        "Translate with i18n: { filter_types:, period_types:, months:, months_short:, quarters:, half_years:, " \
        "weekdays:, weekdays_short:, placeholder: } or the community.reui_date_selector.* keys."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :value, from: :value_payload
            value :today, from: :today_iso
            value :allow_range
            value :preset_mode, from: :preset_text, if: :preset_mode
            value :apply
            value :input_hint, if: :input_hint
            value :placeholder, from: :placeholder_text
            value :day_format
            value :day_formats, from: :parse_formats
            value :labels, from: :client_labels
            action :command, on: :command
            action :clicked, on: :click
            action :hovered, on: :mouseover
            action :left, on: :mouseleave
            action :keyed, on: :keydown
            action :typed, on: :input
            action :focused, on: :focusin
            action :blurred, on: :focusout
            action :tabbed, on: "poetry:tabs:change"
            action :morphed, on: "turbo:morph-element"
          end
        end
        on(:operator_tabs) { controller(IDENTIFIER) { target :operators } }
        on(:period_tabs) { controller(IDENTIFIER) { target :periods } }
        on(:text_input) { controller(IDENTIFIER) { target :input } }
        on(:clear) { controller(IDENTIFIER) { target :clear } }
        on(:nav) { controller(IDENTIFIER) { target :nav } }
        on(:today) { controller(IDENTIFIER) { target :today } }
        on(:previous) { controller(IDENTIFIER) { target :previous } }
        on(:next) { controller(IDENTIFIER) { target :next } }
        on(:days) { controller(IDENTIFIER) { target :days } }
        on(:calendar) { controller(IDENTIFIER) { target :calendar } }
        on(:view) { controller(IDENTIFIER) { target :view } }
        on(:hidden_input) { controller(IDENTIFIER) { target :field } }
      end

      option :value, ActiveModel::Type::Value.new, doc: "The value: a hash of period:, operator:, the dates and the indices."
      option :name, :string, doc: "The form parameter the hidden inputs submit the value under."
      option :allow_range, :boolean, default: true, doc: "Offers \"between\": ranges of days, months, quarters and years."
      option :period_types, ActiveModel::Type::Value.new,
             doc: "The period tabs offered, of :day, :month, :quarter, :half_year and :year (all by default)."
      option :default_period, :symbol, default: :day, doc: "The period shown when value: names none."
      option :default_operator, :symbol, default: :is, doc: "The operator chosen when value: names none."
      option :preset_mode, :symbol, doc: "Fixes the operator (:is, :before, :after or :between); its tabs are disabled."
      option :show_input, :boolean, default: true, doc: "Shows the text field above the periods."
      option :show_two_months, :boolean, default: true, doc: "Shows two months side by side from the md breakpoint up."
      option :label, :string, doc: "The heading beside the operator tabs (\"Due date\"); it names the selector."
      option :year_range, :integer, default: 10, doc: "How many years the grids list when min_year: or max_year: is nil."
      option :base_year, :integer, doc: "The year that list centres on (today's by default)."
      option :min_year, :integer, default: 2015, doc: "The first year the grids list."
      option :max_year, :integer, default: 2026, doc: "The last year the grids list."
      option :i18n, ActiveModel::Type::Value.new, default: {}, doc: "Labels and names over the defaults (see DEFAULT_I18N)."
      option :input_hint, :string, doc: "Makes the field typeable, and is its placeholder while it has focus."
      option :day_format, :string, default: "%m/%d/%Y", doc: "How a day is written: %d, %-d, %m, %-m and %Y."
      option :day_formats, ActiveModel::Type::Value.new, doc: "The formats a typed day is read in, after day_format:."
      option :week_start, :integer, default: 0, doc: "The calendars' first weekday, 0 for Sunday to 6 for Saturday."
      option :today, ActiveModel::Type::Value.new, doc: "Today, a Date or ISO text (Date.current by default)."
      option :apply, :boolean, default: false, doc: "Picks are a draft until a button's --apply command commits them."

      validates :week_start, inclusion: { in: 0..6 }
      validates :default_operator, inclusion: { in: OPERATORS.map(&:to_sym) }
      validates :preset_mode, inclusion: { in: OPERATORS.map(&:to_sym) }, allow_nil: true

      part "reui-date-selector", "The root: a group named by the label, the controller's element"
      part "reui-date-selector-header", "The row of the label and the operator tabs"
      part "reui-date-selector-label", "The heading that names the selector (label:)"
      part "reui-date-selector-field", "The text field and its clear button"
      part "reui-date-selector-clear", "The button that empties the selection, shown while the field has text"
      part "reui-date-selector-periods", "The row of the period tabs and the month arrows"
      part "reui-date-selector-nav", "The Today, previous and next month buttons, in the day view"
      part "reui-date-selector-days", "The day view: the calendars side by side",
           states: { "data-range" => "set while picks make a range (\"between\")" }
      part "reui-date-selector-months", "The row the calendars share"
      part "reui-date-selector-view", "A period's grid in its scroll area",
           states: { "data-period" => { condition: "always", values: %w[month quarter half-year year] } }
      part "reui-date-selector-years", "The years of a month, quarter or half-year grid"
      part "reui-date-selector-year", "One year's heading and its grid"
      part "reui-date-selector-year-label", "The year's heading, which names its grid"
      part "reui-date-selector-grid", "One year's buttons, or the list of years"
      part "reui-date-selector-value", "A hidden input of the value, with name:"

      # The original's formatDateValue: the value's text in the original's
      # words ("05/10/2025", "Jan 2026 - Mar 2026", "H2 2025", "2024"), or ""
      # when nothing is chosen. i18n: overrides the short names, day_format:
      # is a strftime format.
      def self.format_value(value, i18n: {}, day_format: "%m/%d/%Y")
        names = DEFAULT_I18N.slice(:months_short, :quarters, :half_years).merge(i18n.to_h.symbolize_keys.slice(:months_short, :quarters, :half_years))
        Value.text(value, labels: names.transform_keys(&:to_s), day_format: day_format)
      end

      # The value as the browser keeps it: string keys, ISO dates.
      def self.normalize_value(value) = Value.normalize(value)

      def root_attributes
        own = { "id" => base_id, "role" => "group" }
        if label.present?
          own["aria-labelledby"] = label_id
        else
          own["aria-label"] = word(:select_date)
        end
        super(own)
      end

      private

      def base_id = @base_id ||= poetry_instance_id("reui-date-selector")
      def label_id = "#{base_id}-label"

      # --- the value -----------------------------------------------------

      def selection
        @selection ||= Value.normalize(value, period: first_period, operator: preset_mode || default_operator).tap do |out|
          out["operator"] = preset_mode.to_s if preset_mode
          # A period or an operator the tabs do not offer falls back to the defaults.
          out["period"] = first_period unless offered.include?(out["period"])
          out["operator"] = ([ Value.operator_name(default_operator) ] & operators).first || "is" unless operators.include?(out["operator"])
        end
      end

      def period = selection["period"]
      def operator = selection["operator"]
      def range? = operator == "between" && allow_range
      def start_date = Value.to_date(selection["start_date"])
      def end_date = Value.to_date(selection["end_date"])
      def value_payload = selection
      def display_text = Value.text(selection, labels: client_labels, day_format: day_format)

      def first_period
        wanted = Value.period_name(default_period) || "day"
        offered.include?(wanted) ? wanted : offered.first
      end

      # The period tabs offered, in the original's order.
      def offered
        @offered ||= begin
          given = Array(period_types).filter_map { |type| Value.period_name(type) }
          given.empty? ? PERIODS : PERIODS.select { |type| given.include?(type) }
        end
      end

      def operators = allow_range ? OPERATORS : OPERATORS - [ "between" ]

      # --- dates ---------------------------------------------------------

      def today_date = @today_date ||= Value.to_date(today) || Date.current
      def today_iso = today_date.iso8601

      # The months the calendars show: the start date's, else today's, and
      # the one after.
      def calendar_months
        first = (start_date || today_date).beginning_of_month
        show_two_months ? [ first, first.next_month ] : [ first ]
      end

      def shown_month = calendar_months.first
      def today_hidden? = shown_month == today_date.beginning_of_month
      def future? = shown_month > today_date.beginning_of_month

      def years
        @years ||= if min_year && max_year
                     (min_year..max_year).to_a
        else
                     centre = base_year || today_date.year
                     Array.new(year_range) { |index| centre - (year_range / 2) + index }
        end
      end

      # --- words ---------------------------------------------------------

      def words
        @words ||= begin
          given = deep_symbolize(i18n.to_h)
          defaults = DEFAULT_I18N.to_h do |key, fallback|
            [ key, fallback.is_a?(Hash) ? fallback.to_h { |sub, word| [ sub, translate([ key, sub ], word) ] } : translate([ key ], fallback) ]
          end
          defaults.merge(given) { |_key, base, over| base.is_a?(Hash) && over.is_a?(Hash) ? base.merge(over) : over }
        end
      end

      def translate(path, fallback)
        return date_names(path.first, fallback) if DATE_NAMES.key?(path.first)
        return fallback if fallback.is_a?(Array)

        t("community.reui_date_selector.#{path.join(".")}", default: fallback)
      end

      def date_names(key, fallback)
        source, shape = DATE_NAMES.fetch(key)
        names = I18n.t(source, default: "")
        return fallback unless names.is_a?(Array)

        names = names.drop(1) if shape == :drop
        names = names.map { |name| name.to_s[0, 2] } if shape == :two
        names.size == fallback.size && names.all?(&:present?) ? names : fallback
      end

      def deep_symbolize(hash)
        hash.to_h { |key, item| [ key.to_sym, item.is_a?(Hash) ? deep_symbolize(item) : item ] }
      end

      def word(key) = words.fetch(key)
      def operator_word(type) = words.fetch(:filter_types).fetch(type.to_sym)
      def period_word(type) = words.fetch(:period_types).fetch(type.tr("-", "_").to_sym)
      def placeholder_text = word(:placeholder)
      def preset_text = preset_mode.to_s

      def client_labels
        { "months_short" => words[:months_short], "quarters" => words[:quarters], "half_years" => words[:half_years] }
      end

      # The formats a typed day is read in: day_format: first, then the
      # given ones or the original's alternatives.
      def parse_formats
        rest = day_formats.presence || [ "%d/%m/%Y", "%Y-%m-%d", "%m-%d-%Y", "%d-%m-%Y" ]
        ([ day_format ] + Array(rest)).uniq
      end

      # --- parts ---------------------------------------------------------

      def operator_tabs
        tabs = Poetry::Ui::Tabs::Component.new(default: operator, label: word(:operator_label),
                                               class: [ css(:operators), (css(:operators_locked) if preset_mode) ].compact.join(" "),
                                               **stimulus_attributes_for(:operator_tabs))
        render(tabs) do |list|
          operators.each do |type|
            list.with_tab(operator_word(type), value: type, panel: false, disabled: preset_mode.present? && type != operator)
          end
        end
      end

      def period_tabs
        tabs = Poetry::Ui::Tabs::Component.new(default: period, label: word(:period_label), class: css(:period_tabs),
                                               **stimulus_attributes_for(:period_tabs))
        render(tabs) do |list|
          offered.each { |type| list.with_tab(period_word(type), value: type, panel: false) }
        end
      end

      def input_field
        attrs = { type: "text", value: display_text, placeholder: placeholder_text, class: css(:input),
                  "aria-label": label.presence || word(:select_date), autocomplete: "off" }
        attrs[:readonly] = true if input_hint.blank?
        render Poetry::Ui::Input::Component.new(**attrs, **stimulus_attributes_for(:text_input))
      end

      def clear_attributes
        attrs = { "type" => "button", "aria-label" => word(:clear) }
        attrs["hidden"] = true if display_text.empty?
        element_attributes(:clear, attrs)
      end

      def nav_attributes
        attrs = {}
        attrs["hidden"] = true unless period == "day"
        element_attributes(:nav, attrs)
      end

      def nav_button(which, label, icon, hidden: false)
        options = { variant: :ghost, size: :icon, class: css(:nav_button), label: label }
        options[:title] = label if which == :today
        options[:hidden] = true if hidden
        render(Poetry::Ui::Button::Component.new(**options, **stimulus_attributes_for(which))) { icon }
      end

      def today_icons
        safe_join(
          [ [ "future", :"corner-up-left" ], [ "past", :"corner-up-right" ] ].map do |direction, name|
            render Poetry::Ui::Icon::Component.new(name: name, "data-direction": direction,
                                                   hidden: (direction == "future") != future?)
          end
        )
      end

      def days_attributes
        attrs = {}
        attrs["hidden"] = true unless period == "day"
        attrs["data-range"] = "" if range?
        element_attributes(:days, attrs)
      end

      # One of the calendars: Poetry's, with the selector's names, its
      # selection, and no arrows of its own.
      def calendar(month, index)
        options = { month: month, today: today_date, week_start: week_start, fixed_weeks: false, key: "#{base_id}-#{index}",
                    month_names: words[:months], day_names: words[:weekdays], weekday_labels: words[:weekdays_short],
                    class: [ css(:calendar), (css(:calendar_second) if index.positive?) ].compact.join(" ") }
        if range?
          options.merge!(mode: :range, selected: [ start_date, end_date ])
        else
          options[:selected] = start_date
        end
        render Calendar.new(**options, **stimulus_attributes_for(:calendar))
      end

      def view_attributes(type)
        attrs = { "data-period" => type }
        attrs["hidden"] = true unless period == type
        element_attributes(:view, attrs)
      end

      def year_heading_id(type, year) = "#{base_id}-#{type}-#{year}"

      def grid_attributes(type, year)
        element_attributes(:grid, { "role" => "group", "aria-labelledby" => year_heading_id(type, year),
                                    "class" => [ css(:grid), css(:"columns_#{GRIDS.fetch(type)[2]}") ].join(" ") })
      end

      # One month, quarter or half-year button: Poetry's outline Button,
      # painted as the chosen one or as inside the range by data attributes.
      def cell(type, year, index, word)
        selected, inside = cell_state(type, year, index)
        options = { variant: :outline, size: :sm, class: css(:cell), "data-year": year, "data-index": index,
                    "aria-pressed": selected.to_s }
        options[:"data-selected"] = "" if selected
        options[:"data-in-range"] = "" if inside
        render(Poetry::Ui::Button::Component.new(**options)) { word }
      end

      def year_cell(year)
        selected, inside = year_state(year)
        options = { variant: :outline, size: :sm, class: css(:cell), "data-year": year, "data-index": 0,
                    "aria-pressed": selected.to_s }
        options[:"data-selected"] = "" if selected
        options[:"data-in-range"] = "" if inside
        render(Poetry::Ui::Button::Component.new(**options)) { year.to_s }
      end

      # Whether a grid button is chosen, and whether it sits inside a range,
      # as the original decides it.
      def cell_state(type, year, index)
        return [ false, false ] unless period == type

        field = GRIDS.fetch(type).first
        starts = selection["range_start"]
        ends = selection["range_end"]
        chosen = (selection["year"] == year && selection[field] == index) ||
                 (starts && starts["year"] == year && starts["value"] == index) ||
                 (ends && ends["year"] == year && ends["value"] == index)
        key = (year * 100) + index
        inside = starts && ends && key.between?((starts["year"] * 100) + starts["value"], (ends["year"] * 100) + ends["value"])
        [ chosen ? true : false, inside && !chosen ? true : false ]
      end

      def year_state(year)
        return [ false, false ] unless period == "year"

        starts = selection["range_start"]
        ends = selection["range_end"]
        chosen = (selection["year"] == year && !starts && !ends) || starts&.dig("year") == year || ends&.dig("year") == year
        inside = starts && ends && year.between?(starts["year"], ends["year"])
        [ chosen ? true : false, inside && !chosen ? true : false ]
      end

      def scroll_area(type, &)
        render(Poetry::Ui::ScrollArea::Component.new(label: period_word(type), class: css(:scroller)), &)
      end

      # The hidden inputs: one per place in the value, empty when unset.
      def fields
        FIELDS.map do |place|
          key, sub = place.split(".")
          held = sub ? selection.dig(key, sub) : selection[key]
          param = sub ? "#{name}[#{key}][#{sub}]" : "#{name}[#{key}]"
          element_tag(:input, **element_attributes(:value, { "type" => "hidden", "name" => param, "value" => held.to_s,
                                                             "data-key" => place }, stimulus: :hidden_input))
        end
      end
    end
  end
end
