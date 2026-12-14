# frozen_string_literal: true

module Community
  module KiboUiGantt
    # A timeline board of dated features: a sidebar listing the features by
    # group, each with a dot in its status colour and its duration ("8
    # months"), beside a timeline that scrolls sideways under a year over
    # month header (or quarters, or days), a ruled column per month (or
    # day), each feature a card stretched from its start to its end,
    # markers as tinted labels with a line down the board, and a line at
    # today.
    #
    # The server works out every date: the header, the columns, each
    # card's left edge and width, the markers, the durations. In the
    # browser the controller opens the board scrolled to today and lets a
    # person move a card along the timeline, or stretch it by either edge,
    # snapping to a day; the arrow keys on a focused card move it a day and
    # Shift with an arrow moves its end. A drop rewrites the card and its
    # duration and dispatches community--kibo-ui-gantt:move with
    # { id, startAt, endAt }. A right click on a card opens Poetry's
    # ContextMenu (View feature, Copy link, Remove from roadmap); on a
    # marker, Remove marker. Hovering the empty board shows an add button
    # in the column under the pointer, and the header a button that
    # creates a marker on the day under the pointer; both say so in events.
    #
    # Adapted from Kibo UI's gantt (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The React version
    # composes context-driven parts (provider, sidebar, groups, items,
    # header, feature list, rows, markers, today, the marker trigger); this
    # one renders them from data.
    #
    # @example A roadmap by month, the features grouped
    #   <%= kibo_ui_gantt(features: @features.map { |feature|
    #         { id: feature.id, name: feature.name, start_at: feature.starts_on, end_at: feature.ends_on,
    #           group: feature.team.name, status: { name: feature.status.name, color: feature.status.color },
    #           owner: { name: feature.owner.name, image: feature.owner.avatar_url } }
    #       }, markers: [{ id: "launch", date: Date.new(2026, 10, 1), label: "Launch" }],
    #       class: "h-96 border") %>
    # @example Rooms booked by day, several stays on one row, nothing to move
    #   <%= kibo_ui_gantt(features: stays.map { |stay|
    #         { id: stay.id, name: stay.guest, start_at: stay.arrives_on, end_at: stay.leaves_on,
    #           group: "Rooms", lane: stay.room.name, status: { name: "Confirmed", color: "#10B981" } }
    #       }, range: :daily, read_only: true, class: "h-80 border") %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_gantt

      IDENTIFIER = "community--kibo-ui-gantt"
      RANGES = %i[daily monthly quarterly].freeze
      # A column's width at zoom 100, in pixels: a day, a month, a month.
      COLUMN_WIDTHS = { daily: 50, monthly: 150, quarterly: 100 }.freeze
      # A row's height, in pixels; a card is 4px shorter.
      ROW_HEIGHT = 36

      # One feature: its dates place its card; its status names and colours its dot.
      Feature = Data.define(:id, :name, :start_at, :end_at, :status, :color, :group, :lane, :owner, :image)
      # One marker: a dated label, its tint the host's classes.
      Marker = Data.define(:id, :date, :label, :tint)
      # A card on a row, and the line of the row it sits on (lanes stack the
      # cards that overlap).
      Bar = Data.define(:feature, :line)
      # One row: a sidebar item and a timeline row. A lane's row spans its
      # features, coloured by the first.
      Row = Data.define(:index, :id, :name, :status, :color, :start_at, :end_at, :bars, :lines)
      # A sidebar group and its rows.
      Group = Data.define(:name, :rows)
      # A header block (a year, a quarter or a month) and its cells.
      Block = Data.define(:title, :cells)
      # One header cell and the column under it.
      Cell = Data.define(:label, :weekday, :secondary)

      # The words a host can translate under community.kibo_ui_gantt.
      WORDS = {
        label: "Timeline", issues: "Issues", duration: "Duration", today: "Today",
        quarter: "Q%{quarter} %{year}", month: "%{month} %{year}",
        view: "View feature", copy_link: "Copy link", remove: "Remove from roadmap",
        remove_marker: "Remove marker", feature_menu: "Feature", marker_menu: "Marker",
        add: "Add feature", create_marker: "Create marker on %{date}", dates: "%{start} to %{end}",
        hint: "Arrow keys move it a day; Shift with an arrow key moves its end."
      }.freeze
      # The duration words, Rails' own (datetime.distance_in_words).
      DISTANCES = %i[x_days about_x_months x_months about_x_years over_x_years almost_x_years].freeze

      AGENT_RULES = [
        "features: is an array of { id:, name:, start_at:, end_at:, status: { name:, color: }, group:, lane:, " \
        "owner: { name:, image: } } hashes; a feature with no start_at: or end_at: is left off.",
        "Give the board a height with class: (h-96, max-h-[32rem]); it scrolls both ways inside it.",
        "A drop or an arrow key moves a feature in the browser and dispatches community--kibo-ui-gantt:move with " \
        "{ id, startAt, endAt } (ISO dates); nothing posts. read_only: true leaves every change out.",
        "A status colour or a marker tint is the host's data: the colour is written as an inline style, the tint " \
        "is classes the host's stylesheet must hold."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :range, from: :range_name
            value :column_width
            value :start, from: :start_iso
            value :today, from: :today_iso
            value :read_only
            value :words, from: :words_json
            action :choose, on: "poetry:menu:select"
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :timeline do
          controller IDENTIFIER.to_sym do
            target :timeline
            action :hover, on: :pointermove
            action :leave, on: :pointerleave
          end
        end
        on :feature do
          controller(IDENTIFIER.to_sym) { target :feature }
        end
        on :grip do
          controller IDENTIFIER.to_sym do
            action :key, on: :keydown
            action :release, on: :keyup
            action :flush, on: :focusout
            action :open, on: :click
          end
        end
        on :item do
          controller IDENTIFIER.to_sym do
            target :item
            action :pick, on: :click
          end
        end
        on :adder do
          controller IDENTIFIER.to_sym do
            target :adder
            action :add, on: :click
          end
        end
        on :creator do
          controller(IDENTIFIER.to_sym) { target :creator }
        end
        on :creator_button do
          controller IDENTIFIER.to_sym do
            action :create, on: :click
            action :nudge, on: :keydown
          end
        end
        on :marker do
          controller(IDENTIFIER.to_sym) { target :marker }
        end
      end

      option :features, ActiveModel::Type::Value.new, default: [].freeze,
                                                      doc: "The features: { id:, name:, start_at:, end_at:, " \
                                                           "status: { name:, color: }, group:, lane:, " \
                                                           "owner: { name:, image: } } hashes."
      option :markers, ActiveModel::Type::Value.new, default: [].freeze,
                                                     doc: "The markers: { id:, date:, label:, class: } hashes; " \
                                                          "class: tints the label and the line in place of bg-card."
      option :range, :symbol, default: :monthly, doc: "The column unit: :monthly (a month a column, years over " \
                                                      "months), :quarterly (quarters over months) or :daily (months " \
                                                      "over days)."
      option :zoom, :integer, default: 100, doc: "The column width, in percent of 150px (monthly), 100px " \
                                                 "(quarterly) or 50px (daily)."
      option :today, ActiveModel::Type::Value.new, doc: "The day the today line marks and the board opens on (a " \
                                                        "Date, a Time or an ISO string); Date.current when blank."
      option :show_today, :boolean, default: true, doc: "Draws the today line and its label."
      option :sidebar, :boolean, default: true, doc: "Renders the sidebar of groups, names and durations."
      option :read_only, :boolean, default: false, doc: "Leaves out moving and resizing, the menus' changes, the " \
                                                        "add button and the marker trigger."
      option :menu, :boolean, doc: "Gives each card the right-click menu; on unless read_only:."
      option :add_item, :boolean, doc: "Shows the add button in the column under the pointer; on unless read_only:."
      option :create_marker, :boolean, doc: "Shows the marker trigger over the header; on unless read_only:."
      option :label, :string, doc: "The board's accessible name; \"Timeline\" when blank."

      validates :range, inclusion: { in: RANGES }
      validates :zoom, numericality: { greater_than: 0 }

      part "kibo-ui-gantt", "The board: a named region that scrolls both ways, the sidebar beside the timeline",
           states: { "data-sidebar" => "the sidebar is shown", "data-read-only" => "nothing on the board moves",
                     "data-range" => { condition: "always - the column unit", values: %w[daily monthly quarterly] } },
           vars: { "--kibo-ui-gantt-column-width" => "a column's width: the range's width times zoom:" }
      part "kibo-ui-gantt-sidebar", "The sidebar, held at the left while the timeline scrolls"
      part "kibo-ui-gantt-sidebar-header", "The sidebar's head: Issues and Duration"
      part "kibo-ui-gantt-sidebar-group", "One group of rows, named"
      part "kibo-ui-gantt-sidebar-group-name", "The group's name"
      part "kibo-ui-gantt-sidebar-item", "One row's button: it scrolls the timeline to the row and dispatches :select"
      part "kibo-ui-gantt-sidebar-item-status", "The dot in the row's status colour, named by the status"
      part "kibo-ui-gantt-sidebar-item-name", "The feature's (or the lane's) name"
      part "kibo-ui-gantt-sidebar-item-duration", "How long the row runs; the controller rewrites it after a move"
      part "kibo-ui-gantt-timeline", "The timeline: the header over the columns, the rows, the markers"
      part "kibo-ui-gantt-header", "The header row, held at the top while the board scrolls"
      part "kibo-ui-gantt-header-block", "A year, a quarter or a month of the header"
      part "kibo-ui-gantt-header-title", "The block's title, held at the left edge of the timeline"
      part "kibo-ui-gantt-header-cell", "A column's heading: a month, or a day and its weekday"
      part "kibo-ui-gantt-body", "The rows over the columns"
      part "kibo-ui-gantt-columns", "The ruled columns behind the rows"
      part "kibo-ui-gantt-column", "One column", states: { "data-secondary" => "a weekend day, on the secondary fill" }
      part "kibo-ui-gantt-adder", "The add button in the column under the pointer", states: { "data-shown" => "shown" }
      part "kibo-ui-gantt-features", "The rows, in groups"
      part "kibo-ui-gantt-group", "One group's rows, below a gap the group's name takes in the sidebar"
      part "kibo-ui-gantt-row", "One row of the timeline"
      part "kibo-ui-gantt-feature", "A feature's card in its place, the element a drag moves",
           states: { "data-dragging" => "a pointer is moving it or one of its edges" }
      part "kibo-ui-gantt-feature-button", "The card's button: a drag or the arrow keys move it, a click selects it"
      part "kibo-ui-gantt-feature-name", "The feature's name, cut short where it does not fit"
      part "kibo-ui-gantt-feature-handle", "An edge a drag stretches",
           states: { "data-edge" => { condition: "always - which edge", values: %w[start end] } }
      part "kibo-ui-gantt-feature-handle-date", "The edge's date, shown while it is hovered or dragged"
      part "kibo-ui-gantt-marker", "A marker: its label at the top and its line down the board"
      part "kibo-ui-gantt-today", "The today line and its label"
      part "kibo-ui-gantt-marker-label", "The label: the name, the date opening below it on hover"
      part "kibo-ui-gantt-marker-date", "The marker's date"
      part "kibo-ui-gantt-marker-line", "The line down the board"
      part "kibo-ui-gantt-creator", "The marker trigger over the header, at the pointer's day"
      part "kibo-ui-gantt-creator-date", "The day the trigger would mark"

      # The board's own root markup: a named region the keyboard can scroll.
      def root_attributes
        own = { "role" => "region", "tabindex" => "0", "aria-label" => label.presence || say(:label),
                "data-range" => range.to_s, "style" => "--kibo-ui-gantt-column-width: #{format("%gpx", column_width)}" }
        own["data-sidebar"] = "" if sidebar
        own["data-read-only"] = "" if read_only
        super(own)
      end

      # The features read from the option; one with no start or end day
      # (or one that does not read as a date) is left off the board.
      #
      # @return [Array<Feature>]
      def feature_list
        @feature_list ||= Array(features).filter_map do |raw|
          feature = raw.to_h.with_indifferent_access
          start_at = to_date(feature[:start_at]) or next
          end_at = to_date(feature[:end_at]) or next
          status = (feature[:status] || {}).to_h.with_indifferent_access
          owner = (feature[:owner] || {}).to_h.with_indifferent_access
          group = feature[:group].is_a?(Hash) ? feature[:group].with_indifferent_access[:name] : feature[:group]
          Feature.new(id: feature[:id].to_s, name: feature[:name].to_s, start_at:, end_at: [ end_at, start_at ].max,
                      status: status[:name].to_s, color: safe_color(status[:color]), group: group.to_s,
                      lane: feature[:lane].presence&.to_s, owner: owner[:name].presence&.to_s,
                      image: owner[:image].presence&.to_s)
        end
      end

      # A column's width in pixels.
      def column_width = (COLUMN_WIDTHS.fetch(range) * zoom / 100.0).round(2)

      private

      def say(key) = t("community.kibo_ui_gantt.#{key}", default: WORDS.fetch(key))

      def range_name = range.to_s

      def daily? = range == :daily

      def today_date = @today_date ||= to_date(today) || Date.current

      def today_iso = today_date.iso8601

      def start_iso = timeline_start.iso8601

      def menu? = menu.nil? ? !read_only : menu

      def adder? = add_item.nil? ? !read_only : add_item

      def creator? = create_marker.nil? ? !read_only : create_marker

      # --- the dates --------------------------------------------------------

      # The years the timeline covers: the year before today's to the year
      # after, widened to every feature and marker.
      def years
        @years ||= begin
          dates = feature_list.flat_map { [ it.start_at, it.end_at ] } + marker_list.map(&:date)
          first = [ today_date.year - 1, *dates.map(&:year) ].min
          last = [ today_date.year + 1, *dates.map(&:year) ].max
          (first..last).to_a
        end
      end

      def timeline_start = Date.new(years.first, 1, 1)

      def days_in(date) = Time.days_in_month(date.month, date.year)

      def months_from_start(date) = ((date.year - timeline_start.year) * 12) + date.month - 1

      # A date's place on the timeline, in pixels from its left edge: the
      # start of its day's column (daily), or its month's column plus the
      # day's share of the month.
      def x_of(date)
        return (date - timeline_start).to_i * column_width if daily?

        (months_from_start(date) * column_width) + (date.day * column_width / days_in(date))
      end

      # A card's place: its start's x, and the span to its end's x, at least a day.
      def bar_style(bar)
        feature = bar.feature
        left = x_of(feature.start_at)
        least = daily? ? column_width : column_width / days_in(feature.start_at)
        width = [ x_of(feature.end_at) - left, least ].max
        style = "left: #{left.round}px; width: #{width.round}px"
        bar.line.positive? ? "#{style}; top: #{(bar.line * ROW_HEIGHT) + 2}px" : style
      end

      # A marker's place: its day's share of its month's column, as the
      # original works it out (the middle of its day's column when daily).
      def marker_x(date)
        return ((date - timeline_start).to_i * column_width) + (column_width / 2.0) if daily?

        (months_from_start(date) * column_width) + (date.day * column_width / (days_in(date) - 1))
      end

      def marker_style(date) = "left: #{marker_x(date).round(2)}px"

      # How long from one day to another, in Rails' words, by the original's
      # rules: a single day reads as one day.
      def distance(from, to)
        to = from + 1 if to == from
        days = (to - from).to_i.abs
        return words(:x_days, days) if days < 30
        return words(:about_x_months, (days / 30.0).round) if days < 60

        months = month_difference(*[ from, to ].sort)
        return words(:x_months, (days / 30.0).round) if months < 12

        years, rest = months.divmod(12)
        return words(:about_x_years, years) if rest < 3
        return words(:over_x_years, years) if rest < 9

        words(:almost_x_years, years + 1)
      end

      def words(key, count) = I18n.t("datetime.distance_in_words.#{key}", count:)

      # Whole months from one day to a later one.
      def month_difference(from, to)
        months = ((to.year - from.year) * 12) + to.month - from.month
        (from >> months) > to ? months - 1 : months
      end

      # "Dec 13, 2026", the month's name from I18n.
      def short_date(date) = I18n.l(date, format: "%b %d, %Y")

      # --- what the board shows ---------------------------------------------

      # The groups in the order they first appear, each feature a row, or
      # the features of one lane a row between them.
      def groups
        @groups ||= begin
          count = -1
          feature_list.group_by(&:group).map do |name, members|
            rows = []
            lanes = {}
            members.each do |feature|
              if feature.lane
                rows << feature.lane unless lanes.key?(feature.lane)
                (lanes[feature.lane] ||= []) << feature
              else
                rows << feature
              end
            end
            Group.new(name:, rows: rows.map { it.is_a?(Feature) ? feature_row(count += 1, it) : lane_row(count += 1, it, lanes[it]) })
          end
        end
      end

      def feature_row(index, feature)
        Row.new(index:, id: feature.id, name: feature.name, status: feature.status, color: feature.color,
                start_at: feature.start_at, end_at: feature.end_at, bars: [ Bar.new(feature:, line: 0) ], lines: 1)
      end

      # A lane's row: its features by start, each on the first line free of
      # the ones before it.
      def lane_row(index, lane, members)
        ends = []
        bars = members.sort_by.with_index { |feature, order| [ feature.start_at, order ] }.map do |feature|
          line = ends.index { it <= feature.start_at } || ends.size
          ends[line] = feature.end_at
          Bar.new(feature:, line:)
        end
        Row.new(index:, id: lane, name: lane, status: members.first.status, color: members.first.color,
                start_at: members.map(&:start_at).min, end_at: members.map(&:end_at).max, bars:, lines: [ ends.size, 1 ].max)
      end

      def marker_list
        @marker_list ||= Array(markers).filter_map do |raw|
          marker = raw.to_h.with_indifferent_access
          date = to_date(marker[:date]) or next
          Marker.new(id: marker[:id].to_s, date:, label: marker[:label].to_s, tint: marker[:class].presence&.to_s)
        end
      end

      # The header blocks: years of months, quarters of months, or months of days.
      def blocks
        @blocks ||= years.flat_map do |year|
          case range
          when :monthly then [ Block.new(title: year.to_s, cells: (1..12).map { month_cell(it) }) ]
          when :quarterly
            (1..4).map do |quarter|
              title = say(:quarter).gsub("%{quarter}") { quarter.to_s }.gsub("%{year}") { year.to_s }
              Block.new(title:, cells: (((quarter - 1) * 3) + 1..quarter * 3).map { month_cell(it) })
            end
          else
            (1..12).map do |month|
              first = Date.new(year, month, 1)
              title = say(:month).gsub("%{month}") { month_names[month].to_s }.gsub("%{year}") { year.to_s }
              Block.new(title:, cells: (first..first.end_of_month).map { day_cell(it) })
            end
          end
        end
      end

      def month_cell(month) = Cell.new(label: abbr_month_names[month].to_s, weekday: nil, secondary: false)

      def day_cell(date)
        Cell.new(label: date.day.to_s, weekday: abbr_day_names[date.wday].to_s.first, secondary: date.saturday? || date.sunday?)
      end

      def month_names = @month_names ||= I18n.t("date.month_names", default: Date::MONTHNAMES)

      def abbr_month_names = @abbr_month_names ||= I18n.t("date.abbr_month_names", default: Date::ABBR_MONTHNAMES)

      def abbr_day_names = @abbr_day_names ||= I18n.t("date.abbr_day_names", default: Date::ABBR_DAYNAMES)

      def words_json
        { months: abbr_month_names.drop(1), dates: say(:dates), create: say(:create_marker),
          distance: DISTANCES.index_with { I18n.t("datetime.distance_in_words.#{it}") } }.to_json
      end

      # --- markup -----------------------------------------------------------

      def hint_id = @hint_id ||= "#{poetry_instance_id("kibo-ui-gantt")}-hint"

      def item_attributes(row)
        attrs = { "type" => "button", "class" => css(:sidebar_item), "data-kibo-ui-gantt-row" => row.index.to_s,
                  "data-kibo-ui-gantt-id" => row.id }
        if row.lines > 1
          attrs["style"] = "height: #{row.lines * ROW_HEIGHT}px"
          attrs["data-kibo-ui-gantt-lines"] = row.lines.to_s
        end
        element_attributes(:sidebar_item, attrs, stimulus: :item)
      end

      # A sidebar group: a group named by its name, when it has one.
      def group_attributes(group)
        attrs = { "data-slot" => "kibo-ui-gantt-sidebar-group" }
        attrs.merge!("role" => "group", "aria-label" => group.name) if group.name.present?
        attrs
      end

      def row_attributes(row)
        attrs = { "data-kibo-ui-gantt-row" => row.index.to_s }
        if row.lines > 1
          attrs["style"] = "height: #{row.lines * ROW_HEIGHT}px"
          attrs["data-kibo-ui-gantt-lines"] = row.lines.to_s
        end
        element_attributes(:row, attrs)
      end

      def feature_attributes(row, bar)
        attrs = { "style" => bar_style(bar), "data-kibo-ui-gantt-row" => row.index.to_s,
                  "data-kibo-ui-gantt-id" => bar.feature.id, "data-kibo-ui-gantt-start" => bar.feature.start_at.iso8601,
                  "data-kibo-ui-gantt-end" => bar.feature.end_at.iso8601 }
        attrs["data-kibo-ui-gantt-line"] = bar.line.to_s if bar.line.positive?
        element_attributes(:feature, attrs)
      end

      def status_dot(row)
        attrs = { "data-slot" => "kibo-ui-gantt-sidebar-item-status", "class" => css(:dot) }
        if row.color
          attrs["style"] = "background-color: #{row.color}"
          attrs["data-kibo-ui-gantt-color"] = row.color
        end
        if row.status.present?
          attrs.merge!("role" => "img", "aria-label" => row.status)
        else
          attrs["aria-hidden"] = "true"
        end
        element_tag(:span, "", **attrs)
      end

      # A feature's card: Poetry's Card holding the button that drags, its
      # name and its owner's avatar, inside Poetry's ContextMenu when the
      # board has the menu.
      def feature_card(feature)
        return card(feature) unless menu?

        menu = Poetry::Ui::ContextMenu::Component.new(label: say(:feature_menu), class: css(:menu_root))
        render(menu) do |context|
          context.with_trigger(tag: :div, class: css(:menu_trigger)) { card(feature) }
          context.with_item("data-kibo-ui-gantt-action" => "view", "data-kibo-ui-gantt-id" => feature.id) do
            safe_join([ icon(:eye), say(:view) ])
          end
          context.with_item("data-kibo-ui-gantt-action" => "copy-link", "data-kibo-ui-gantt-id" => feature.id) do
            safe_join([ icon(:link), say(:copy_link) ])
          end
          unless read_only
            context.with_item(variant: :destructive, "data-kibo-ui-gantt-action" => "remove",
                              "data-kibo-ui-gantt-id" => feature.id) { safe_join([ icon(:trash), say(:remove) ]) }
          end
        end
      end

      def card(feature)
        render(Poetry::Ui::Card::Component.new(class: css(:card), content_class: css(:card_content))) do
          element_tag(:button, **grip_attributes(feature)) do
            safe_join([ element_tag(:span, feature.name, "data-slot" => "kibo-ui-gantt-feature-name", class: css(:name)),
                        avatar(feature), dates_text(feature) ].compact)
          end
        end
      end

      def grip_attributes(feature)
        attrs = { "type" => "button", "class" => css(:feature_button) }
        unless read_only
          attrs["aria-describedby"] = hint_id
          attrs["aria-keyshortcuts"] = "ArrowLeft ArrowRight Shift+ArrowLeft Shift+ArrowRight"
        end
        element_attributes(:feature_button, attrs, stimulus: :grip)
      end

      # The card's dates, read with its name.
      def dates_text(feature)
        text = say(:dates).gsub("%{start}") { short_date(feature.start_at) }.gsub("%{end}") { short_date(feature.end_at) }
        element_tag(:span, ", #{text}", class: css(:sr_only), "data-kibo-ui-gantt-dates" => "")
      end

      # The owner's avatar, named by the owner, the first two letters of the
      # name beneath the image.
      def avatar(feature)
        return unless feature.owner

        avatar = Poetry::Ui::Avatar::Component.new(src: feature.image, label: feature.owner, size: :sm, class: css(:avatar))
        render(avatar) { feature.owner[0, 2] }
      end

      def icon(name) = render(Poetry::Ui::Icon::Component.new(name:))

      def handle(feature, edge)
        date = edge == :start ? feature.start_at : feature.end_at
        element_tag(:div, "data-slot" => "kibo-ui-gantt-feature-handle", "data-edge" => edge.to_s, "aria-hidden" => "true",
                          "class" => css(:"handle_#{edge}")) do
          safe_join([ element_tag(:div, "", class: css(:"grip_#{edge}")),
                      element_tag(:div, short_date(date), "data-slot" => "kibo-ui-gantt-feature-handle-date",
                                                          class: css(:handle_date)) ])
        end
      end

      # A marker's label, inside Poetry's ContextMenu (Remove marker) unless
      # the board is read only.
      def marker_label(marker)
        return plain_label(marker.label, marker.date, marker.tint) if read_only

        menu = Poetry::Ui::ContextMenu::Component.new(label: say(:marker_menu), focusable_surface: true,
                                                      class: css(:marker_hold))
        render(menu) do |context|
          context.with_trigger(tag: :div, class: label_class(marker.tint)) { label_content(marker.label, marker.date) }
          context.with_item(variant: :destructive, "data-kibo-ui-gantt-action" => "remove-marker",
                            "data-kibo-ui-gantt-id" => marker.id) { safe_join([ icon(:trash), say(:remove_marker) ]) }
        end
      end

      # A label with no menu (today's, or a marker's on a read-only board).
      def plain_label(text, date, tint)
        element_tag(:div, class: css(:marker_hold)) do
          element_tag(:div, label_content(text, date), "data-slot" => "kibo-ui-gantt-marker-label", class: label_class(tint))
        end
      end

      def label_content(text, date)
        safe_join([ text, element_tag(:span, short_date(date), "data-slot" => "kibo-ui-gantt-marker-date", class: css(:marker_date)) ])
      end

      # The host's tint replaces the card fill and the foreground, as the
      # original's class merge does.
      def label_class(tint) = css(:marker_label, class: tint || css(:marker_tint))

      def line_class(tint) = css(:marker_line, class: tint || css(:marker_tint))

      def marker_attributes(marker)
        element_attributes(:marker, { "class" => css(:marker), "style" => marker_style(marker.date),
                                      "data-kibo-ui-gantt-x" => marker_x(marker.date).round(2).to_s,
                                      "data-kibo-ui-gantt-id" => marker.id })
      end

      def today_attributes
        element_attributes(:marker, { "data-slot" => "kibo-ui-gantt-today", "class" => css(:marker),
                                      "style" => marker_style(today_date),
                                      "data-kibo-ui-gantt-x" => marker_x(today_date).round(2).to_s })
      end

      def creator_attributes
        element_attributes(:creator, { "class" => css(:creator_hold), "style" => "translate: #{marker_x(today_date).round(2)}px 0",
                                       "data-kibo-ui-gantt-date" => today_iso })
      end

      def creator_button_attributes
        element_attributes(nil, { "type" => "button", "class" => css(:creator_button),
                                  "aria-label" => say(:create_marker).gsub("%{date}") { short_date(today_date) } },
                           stimulus: :creator_button)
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
        color if color.present? && color.match?(/\A[#\w(),.%\s\/+-]+\z/)
      end
    end
  end
end
