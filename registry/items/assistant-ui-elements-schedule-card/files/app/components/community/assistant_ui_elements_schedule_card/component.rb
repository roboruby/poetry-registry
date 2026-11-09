# frozen_string_literal: true

module Community
  module AssistantUiElementsScheduleCard
    # A scheduled task as a card: a clock tile, the task's name and cadence, a
    # switch that pauses or resumes it, the next run (or "paused") and a
    # short list of recent runs with a check or a cross. The switch flips at
    # once in the browser; with toggle_url: it is a form posting
    # enabled=true|false to that url, and the host's reply (a Turbo Stream
    # replacing the card by its id, or a morph) is the truth. Without the url
    # it is a plain button, as the original renders it without onToggle.
    #
    # Adapted from @assistant-ui/elements-schedule-card (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Composes assistant-ui-elements-surfaces for the paper, field and mono
    # classes.
    #
    # @example
    #   <%= assistant_ui_elements_schedule_card(name: "Morning digest", cadence: "every weekday · 9:00", next_run: "Tomorrow, 9:00",
    #         enabled: true, history: [{ id: "r1", at: "Today, 9:00", ok: true }], toggle_url: toggle_schedule_path(schedule), id: dom_id(schedule)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_schedule_card

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "history: is [{id:, at:, ok:}], newest first (id: is the host's, not rendered); ok: true draws a check, false a cross.",
        "toggle_url: absent renders the switch as an inert button; present, it posts enabled=true|false and the server replies with the card re-rendered (same id:)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-schedule-card" do
            register
            action :toggled, on: "submit"
            action :settled, on: "turbo:submit-end"
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :name, :string, required: true, doc: "The task's name."
      option :cadence, :string, required: true, doc: "How often it runs, in words (every weekday · 9:00)."
      option :next_run, :string, required: true, doc: "When it runs next; shown while enabled."
      option :enabled, :boolean, default: false, doc: "true when the schedule is running; false shows paused."
      option :history, ActiveModel::Type::Value.new, default: [], doc: "Recent runs [{id:, at:, ok:}]."
      option :toggle_url, :string, doc: "Where the switch posts enabled=true|false; without it the switch is inert."

      part "assistant-ui-elements-schedule-card", "The card",
           states: { "data-enabled" => { condition: "always", values: %w[true false] } }
      part "assistant-ui-elements-schedule-card-icon", "The clock tile"
      part "assistant-ui-elements-schedule-card-name", "The task's name"
      part "assistant-ui-elements-schedule-card-cadence", "The cadence"
      part "assistant-ui-elements-schedule-card-switch", "The pause and resume switch (role switch)"
      part "assistant-ui-elements-schedule-card-thumb", "The switch's thumb"
      part "assistant-ui-elements-schedule-card-next", "The next-run row"
      part "assistant-ui-elements-schedule-card-next-value", "The next run, shown while enabled"
      part "assistant-ui-elements-schedule-card-paused", "The word paused, shown while paused"
      part "assistant-ui-elements-schedule-card-history", "The recent runs"
      part "assistant-ui-elements-schedule-card-run", "One run",
           states: { "data-ok" => { condition: "always", values: %w[true false] } }
      part "assistant-ui-elements-schedule-card-run-at", "A run's time"
      part "assistant-ui-elements-schedule-card-run-status", "A run's ok or failed label"

      def root_attributes
        super("data-enabled" => enabled.to_s)
      end

      private

      def paper = SURFACES::PAPER
      def field = SURFACES::FIELD
      def mono = SURFACES::MONO

      def runs = Array(history).map { |run| run.to_h.with_indifferent_access }

      def switch_label(on) = "#{on ? "Pause" : "Resume"} #{name}"

      def icon_tag(icon, element) = render(Poetry::Ui::Icon::Component.new(name: icon, class: css(element), "aria-hidden": "true"))

      def switch_button
        button_tag(type: toggle_url.present? ? "submit" : "button", name: ("enabled" if toggle_url.present?),
                   value: ((!enabled).to_s if toggle_url.present?), role: "switch", "aria-checked": enabled.to_s,
                   "aria-label": switch_label(enabled), class: css(:switch),
                   data: { slot: "assistant-ui-elements-schedule-card-switch" }) do
          element_tag(:span, "", class: css(:thumb), data: { slot: "assistant-ui-elements-schedule-card-thumb" })
        end
      end
    end
  end
end
