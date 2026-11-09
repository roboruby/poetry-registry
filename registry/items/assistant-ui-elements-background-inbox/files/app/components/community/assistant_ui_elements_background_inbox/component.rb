# frozen_string_literal: true

module Community
  module AssistantUiElementsBackgroundInbox
    # A small inbox of runs working elsewhere: a header that counts the ready
    # runs (or those in flight), then one row per run with a state icon, its
    # title, an optional summary and the elapsed time. With collect_url: each
    # row is a form that POSTs to collect that run.
    #
    # Adapted from assistant-ui's elements-background-inbox (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_background_inbox(runs: runs, collect_url: "/runs/:id/collect") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_background_inbox

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      STATES = %w[running ready failed].freeze

      BACKGROUND_INBOX_RULES = [
        "A run is {id:, title:, state:, elapsed:, summary:}; state is a plain string: running, ready or failed.",
        "collect_url: is a template whose :id is replaced by the run's id; the collect form shows only with it.",
        "A row's DOM id is background_run_<id> and it carries data-state, for Turbo Stream replaces."
      ].freeze

      option :runs, ActiveModel::Type::Value.new, default: [], doc: "The runs, an array of hashes with string or symbol keys."
      option :collect_url, :string, doc: "POST address for collecting a run, with :id standing for the run's id."

      part "assistant-ui-elements-background-inbox", "The inbox root"
      part "assistant-ui-elements-background-inbox-header", "The title and the count"
      part "assistant-ui-elements-background-inbox-count", "The ready or in-flight count"
      part "assistant-ui-elements-background-inbox-row", "One run, a form when collect_url: is set",
           states: { "data-state" => { condition: "the run's state", values: STATES } }
      part "assistant-ui-elements-background-inbox-icon", "The state icon"
      part "assistant-ui-elements-background-inbox-title", "The run's title"
      part "assistant-ui-elements-background-inbox-summary", "The run's summary"
      part "assistant-ui-elements-background-inbox-elapsed", "The elapsed time"

      private

      def rows
        Array(runs).map do |run|
          run = run.to_h.with_indifferent_access
          state = STATES.include?(run[:state].to_s) ? run[:state].to_s : "ready"
          run.merge(state: state)
        end
      end

      def ready_count = rows.count { |r| r[:state] == "ready" }

      def running_count = rows.count { |r| r[:state] == "running" }

      def count_text = ready_count.positive? ? "#{ready_count} ready" : "#{running_count} in flight"

      def count_class = class_names(SURFACES::MONO, "tabular-nums", ready_count.positive? ? SURFACES::LIVE : "text-muted-foreground")

      def mono = SURFACES::MONO

      def row_id(run) = "background_run_#{run[:id]}"

      def collect_path(run) = collect_url.to_s.sub(":id", ERB::Util.url_encode(run[:id].to_s))

      def row_class(run)
        class_names(css(:row), run[:state] == "running" ? "cursor-default" : (collect_url.present? ? "hover:bg-foreground/[0.04]" : nil))
      end

      def title_class(run) = class_names(css(:title), run[:state] == "running" ? "text-muted-foreground" : "text-foreground/90")
    end
  end
end
