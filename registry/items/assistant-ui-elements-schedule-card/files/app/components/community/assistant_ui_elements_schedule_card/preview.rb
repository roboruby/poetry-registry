# frozen_string_literal: true

module Community
  module AssistantUiElementsScheduleCard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          name: "Morning inbox digest", cadence: "every weekday · 9:00", next_run: "Tomorrow, 9:00", enabled: true,
          history: [ { id: "r1", at: "Today, 9:00", ok: true }, { id: "r3", at: "Mon, 9:00", ok: false } ],
          toggle_url: "/schedules/digest/toggle"
        )
      end

      def paused
        render_component(
          name: "Weekly dependency audit", cadence: "mondays · 6:00", next_run: "Mon, 6:00", enabled: false,
          history: [ { id: "a1", at: "Mon, 6:00", ok: true } ]
        )
      end
    end
  end
end
