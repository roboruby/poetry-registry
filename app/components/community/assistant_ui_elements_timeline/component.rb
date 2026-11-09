# frozen_string_literal: true

module Community
  module AssistantUiElementsTimeline
    # A vertical timeline: a time column, a dot per event (filled for past,
    # ringed for now, hollow for future) and a line joining the shown events.
    #
    # Adapted from @assistant-ui/elements-timeline (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_timeline(events: [{ id: "e1", when: "now", time: "09:20", title: "Deploying" }], visible_count: 1) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_timeline

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "events: are hashes {id:, when:, time:, title:, detail:}; when is past, now or future; detail is optional.",
        "visible_count: shows the first n events (clamped); the last shown has no line below it."
      ].freeze

      option :events, ActiveModel::Type::Value.new, default: [], doc: "Events {id:, when:, time:, title:, detail:}, in order."
      option :visible_count, ActiveModel::Type::Value.new, default: 0, doc: "How many events to show."
      option :id, :string, default: nil, doc: "DOM id of the root."

      part "assistant-ui-elements-timeline", "The timeline root"
      part "assistant-ui-elements-timeline-event", "One event row (data-when)"
      part "assistant-ui-elements-timeline-time", "The event time"
      part "assistant-ui-elements-timeline-dot", "The status dot"
      part "assistant-ui-elements-timeline-line", "The line to the next event"
      part "assistant-ui-elements-timeline-title", "The event title"
      part "assistant-ui-elements-timeline-detail", "The event detail"

      def shown
        RANGE.take(Array(events).map { |event| event.to_h.symbolize_keys }, visible_count)
      end

      def dot_class(event_when)
        case event_when.to_s
        when "now" then css(:dot_now)
        when "past" then css(:dot_past)
        when "future" then css(:dot_future)
        end
      end

      def title_class(event_when)
        class_names(css(:title), event_when.to_s == "future" ? css(:title_future) : css(:title_done), (css(:title_now) if event_when.to_s == "now"))
      end

      private

      def mono = SURFACES::MONO
    end
  end
end
