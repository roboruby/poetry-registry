# frozen_string_literal: true

# The calendar with pickers, driven the way a person would: a query that
# matches nothing in the month picker says so; the next arrow moves
# December 2026 on to January 2027 (the pickers, the table's name and the
# weeks follow, the change event carries { month: 1, year: 2027 }) and the
# previous arrow back; typing in the month picker and Enter jumps to
# February, and the year picker's 2027 to February 2027; Enter on the
# focused next arrow steps to March. A write to the month value from
# outside redraws with no event. The calendar without pickers starts its
# weeks on Monday.
root = '#kibo-ui-calendar-pickers [data-slot="kibo-ui-calendar"]'
month_picker = "#{root} [data-community--kibo-ui-calendar-target=\"monthPicker\"]"
year_picker = "#{root} [data-community--kibo-ui-calendar-target=\"yearPicker\"]"
month_trigger = "#{month_picker} [data-slot=\"combobox-trigger\"]"
year_trigger = "#{year_picker} [data-slot=\"combobox-trigger\"]"
previous = "#{root} [data-slot=\"kibo-ui-calendar-previous\"]"
following = "#{root} [data-slot=\"kibo-ui-calendar-next\"]"
open_list = '[data-slot="combobox-content"][data-open]'

# Polls until the block holds or the seconds pass.
soon = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

# What the calendar shows: the pickers' labels, the table's name, the
# weeks, the days outside the month, the first and last dates of the
# month, and the names listed on each day that has features.
state = lambda do
  js(<<~JS)
    (() => {
      const root = document.querySelector(#{root.to_json});
      const dates = Array.from(root.querySelectorAll('[data-slot="kibo-ui-calendar-day"][data-date]'));
      const listed = {};
      for (const day of dates) {
        const names = Array.from(day.querySelectorAll('[data-slot="kibo-ui-calendar-item-name"]')).map((name) => name.textContent);
        const more = day.querySelector('[data-slot="kibo-ui-calendar-more"]');
        if (names.length) listed[day.dataset.date] = more ? [...names, more.textContent] : names;
      }
      return {
        month: root.querySelector('[data-community--kibo-ui-calendar-target="monthPicker"] [data-slot="combobox-value"]').textContent.trim(),
        year: root.querySelector('[data-community--kibo-ui-calendar-target="yearPicker"] [data-slot="combobox-value"]').textContent.trim(),
        title: root.querySelector('[data-slot="kibo-ui-calendar-grid"]').getAttribute("aria-label"),
        weeks: root.querySelectorAll('[data-slot="kibo-ui-calendar-body"] > [data-slot="kibo-ui-calendar-week"]').length,
        outside: root.querySelectorAll('[data-slot="kibo-ui-calendar-day"][data-outside]').length,
        first: dates[0]?.dataset.date,
        last: dates.at(-1)?.dataset.date,
        listed
      };
    })()
  JS
end

# Brings a trigger to the middle of the window before it is pressed.
centre = ->(selector) { js(%(void document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" }))) && wait(0.2) }

js(<<~JS)
  (() => {
    window.kiboUiCalendarChanges = [];
    document.addEventListener("community--kibo-ui-calendar:change", (event) => window.kiboUiCalendarChanges.push(event.detail));
    return true;
  })()
JS
changes = -> { js("window.kiboUiCalendarChanges").map { [ it["month"], it["year"] ] } }

start = state.call
note("on load", start)
expect("it opens on December 2026: both pickers read so and the table is named December 2026") do
  start["month"] == "December" && start["year"] == "2026" && start["title"] == "December 2026"
end
expect("five weeks, from Sunday 29 November to Saturday 2 January, four days outside the month") do
  start["weeks"] == 5 && start["outside"] == 4 && start["first"] == "2026-12-01" && start["last"] == "2026-12-31"
end
expect("the 15th lists three features, then +2 more") do
  start["listed"]["2026-12-15"] == [ "Synergize scalable deliverables", "Incubate visionary web services", "Streamline cross-platform paradigms", "+2 more" ]
end
expect("an item's dot is named by its status and painted in its colour") do
  js(%((() => { const dot = document.querySelector('#{root} [data-date="2026-12-15"] [data-slot="kibo-ui-calendar-item-status"]'); return [dot.getAttribute("role"), dot.getAttribute("aria-label"), getComputedStyle(dot).backgroundColor]; })())) ==
    [ "img", "In Progress", "rgb(245, 158, 11)" ]
end
expect("the arrows are named for a screen reader") do
  attr(previous, "aria-label") == "Previous month" && attr(following, "aria-label") == "Next month"
end

centre.call(month_trigger)
click month_trigger
expect("the month picker opens with its twelve months and the search box takes focus") do
  soon.call { count("#{open_list} [data-slot=\"combobox-item\"]") == 12 && js("document.activeElement.matches('[data-slot=\"combobox-input\"]')") }
end
type "zzz"
expect("a query that matches nothing says No month found and shows no month") do
  soon.call { visible?(text: "No month found") && count("#{open_list} [data-slot=\"combobox-item\"]").zero? }
end
3.times { press "Backspace" }
expect("clearing it brings the twelve months back") { soon.call { count("#{open_list} [data-slot=\"combobox-item\"]") == 12 } }
press "Escape"
expect("Escape closes it with December still chosen, and no change") do
  soon.call { count(open_list).zero? } && state.call["month"] == "December" && changes.call.empty?
end

click following
after_next = nil
expect("next moves to January 2027: the pickers, the table's name and the weeks follow") do
  soon.call do
    after_next = state.call
    after_next["month"] == "January" && after_next["year"] == "2027" && after_next["title"] == "January 2027" &&
      after_next["first"] == "2027-01-01" && after_next["last"] == "2027-01-31"
  end
end
note("after next", after_next)
expect("January's weeks list its features, drawn in the browser") do
  after_next["listed"]["2027-01-13"] == [ "Harness turn-key ROI", "Transform proactive schemas" ] && after_next["listed"].size == 4 &&
    after_next["outside"] == 11
end
expect("a drawn dot is named and painted like the server's") do
  js(%((() => { const dot = document.querySelector('#{root} [data-date="2027-01-13"] [data-slot="kibo-ui-calendar-item-status"]'); return [dot.getAttribute("role"), dot.getAttribute("aria-label"), getComputedStyle(dot).backgroundColor]; })())) ==
    [ "img", "In Progress", "rgb(245, 158, 11)" ]
end
expect("the change event carried { month: 1, year: 2027 }") { changes.call == [ [ 1, 2027 ] ] }

click previous
expect("previous goes back to December 2026, the 15th with its +2 more") do
  soon.call do
    now = state.call
    now["month"] == "December" && now["year"] == "2026" && now["title"] == "December 2026" && now["listed"] == start["listed"]
  end
end
expect("and says so: { month: 12, year: 2026 }") { changes.call == [ [ 1, 2027 ], [ 12, 2026 ] ] }

centre.call(month_trigger)
click month_trigger
soon.call { count("#{open_list} [data-slot=\"combobox-item\"]") == 12 }
type "feb"
expect("typing feb leaves February") { soon.call { count("#{open_list} [data-slot=\"combobox-item\"]") == 1 } }
press "Enter"
february = nil
expect("Enter picks February: February 2026, four whole weeks from Sunday the 1st") do
  soon.call do
    february = state.call
    february["month"] == "February" && february["year"] == "2026" && february["title"] == "February 2026" &&
      february["weeks"] == 4 && february["outside"].zero? && february["listed"].empty?
  end
end
expect("the pick dispatched { month: 2, year: 2026 } once") { changes.call.last(2) == [ [ 12, 2026 ], [ 2, 2026 ] ] }

centre.call(year_trigger)
click year_trigger
expect("the year picker lists 2026 and 2027, the features' years") do
  soon.call { js(%(Array.from(document.querySelectorAll('#{open_list} [data-slot="combobox-item"]')).map((item) => item.dataset.value))) == %w[2026 2027] }
end
click "#{open_list} [data-slot=\"combobox-item\"][data-value=\"2027\"]"
expect("picking 2027 shows February 2027 and its three features") do
  soon.call do
    now = state.call
    now["year"] == "2027" && now["title"] == "February 2027" && now["listed"].keys == %w[2027-02-04 2027-02-17 2027-02-25]
  end
end
expect("the pick dispatched { month: 2, year: 2027 }") { changes.call.last == [ 2, 2027 ] && changes.call.size == 4 }

centre.call(following)
focus following
press "Enter"
expect("Enter on the focused next arrow steps to March 2027") do
  soon.call { state.call["title"] == "March 2027" && state.call["month"] == "March" } && changes.call.last == [ 3, 2027 ]
end

js(%(document.querySelector(#{root.to_json}).setAttribute("data-community--kibo-ui-calendar-month-value", "12")))
expect("a write to the month value from outside shows December 2027 and moves the month picker, with no event") do
  soon.call { state.call["title"] == "December 2027" && state.call["month"] == "December" } && changes.call.size == 5
end
click following
expect("and December 2027's next is January 2028, past the year picker's range: it shows its placeholder") do
  soon.call { state.call["title"] == "January 2028" && state.call["year"] == "Select year" } && changes.call.last == [ 1, 2028 ]
end

headless = '#kibo-ui-calendar-headless [data-slot="kibo-ui-calendar"]'
expect("the calendar without pickers has no date row and starts its weeks on Monday") do
  count("#{headless} [data-slot=\"kibo-ui-calendar-date\"]").zero? &&
    js(%(Array.from(document.querySelectorAll('#{headless} [role="columnheader"]')).map((day) => day.textContent.trim()))) ==
      %w[Mon Tue Wed Thu Fri Sat Sun]
end
