# frozen_string_literal: true

module Community
  module AssistantUiAgentStatus
    # The thread's task summary as one pill: what is running (the one
    # running task's label, or "2 of 5 tasks running"), what waits for
    # input, and how long the earliest running task has run. tray: false is
    # the original's AgentStatus, rendering nothing unless a task runs or
    # waits. tray: true is TaskTray: the same pill, with a chevron, opens a
    # popover listing every task (state icon, label, meta, elapsed,
    # indented by depth), four at a time behind a "Show N more" button.
    #
    # tasks: is the thread's task list in order, each
    # { id:, message_id:, tool_name:, args:, status:, reason:, is_error:,
    # timing: { started_at:, completed_at: }, depth: } with status one of
    # running, requires-action, complete, error (string or symbol keys).
    # The host owns the list and sends a fresh component through a Turbo
    # Stream as tasks change; running clocks tick in the browser.
    #
    # Adapted from @assistant-ui/agent-status (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example The pill
    #   <%= assistant_ui_agent_status(tasks: @thread.tasks) %>
    # @example The tray
    #   <%= assistant_ui_agent_status(tasks: @thread.tasks, tray: true) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_agent_status

      CONTROLLER = :"community--assistant-ui-agent-status"
      TASKS = Community::AssistantUiElementsTaskHelper
      SURFACES = Community::AssistantUiElementsSurfacesHelper
      CARD = Community::AssistantUiElementsTaskCard::Component

      Summary = Struct.new(:total, :running, :waiting, :failed, :started_at, :running_label, keyword_init: true)

      AGENT_RULES = [
        "tasks: is the thread's task list in order: { id:, message_id:, tool_name:, args:, status:, reason:, is_error:, timing: { started_at:, completed_at: }, depth: }.",
        "status is running, requires-action, complete or error; timing is epoch milliseconds.",
        "tray: false renders nothing unless a task runs or waits; tray: true renders nothing only when there are no tasks.",
        "now: (epoch ms) fixes the time running clocks measure against; they then do not tick.",
        "The pill is assistant_ui_elements_agent_status; the clocks are assistant_ui_elements_task."
      ].freeze

      use_stimulus do
        on :tray do
          controller CONTROLLER do
            register
            value :page_size, from: :page_size
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :tray_item do
          controller(CONTROLLER) { target :row }
        end
        on :tray_more do
          controller CONTROLLER do
            target :more
            action :more, on: :click
          end
        end
      end

      option :tasks, ActiveModel::Type::Value.new, default: [], doc: "The thread's tasks, in order."
      option :tray, :boolean, default: false, doc: "true opens a popover listing every task (the original's TaskTray)."
      option :now, :integer,
             doc: "The time running clocks measure against, in epoch ms; set, they show that text and do not tick (defaults to the clock)."

      part "assistant-ui-agent-status", "The root of either variant"
      part "assistant-ui-agent-status-tray", "The task list in the popover"
      part "assistant-ui-agent-status-tray-item", "One task row",
           states: { "data-state" => { condition: "the task's state", values: CARD::STATES } }
      part "assistant-ui-agent-status-tray-more", "The Show N more button"

      # The original's summarize: counts by state, the earliest running
      # start and the first running task's label.
      def self.summarize(tasks)
        tasks = Array(tasks).map { |task| task.to_h.deep_symbolize_keys }
        summary = Summary.new(total: tasks.size, running: 0, waiting: 0, failed: 0)
        tasks.each do |task|
          case state_of(task)
          when "working"
            summary.running += 1
            summary.running_label ||= TASKS.task_label(task[:tool_name], task[:args])
            started = task.dig(:timing, :started_at)
            summary.started_at = started if started && (summary.started_at.nil? || started < summary.started_at)
          when "waiting" then summary.waiting += 1
          when "failed" then summary.failed += 1
          end
        end
        summary
      end

      def self.summary_state(summary)
        return "working" if summary.running.positive?
        return "waiting" if summary.waiting.positive?

        summary.failed.positive? ? "failed" : "done"
      end

      def self.summary_label(summary)
        return summary.running_label if summary.running == 1 && summary.running_label
        return "#{summary.running} of #{plural(summary.total, "task")} running" if summary.running.positive?
        return "#{plural(summary.waiting, "task")} waiting for input" if summary.waiting.positive?
        return "#{plural(summary.total, "task")} done, #{summary.failed} failed" if summary.failed.positive?

        "#{plural(summary.total, "task")} done"
      end

      def self.plural(count, noun) = "#{count} #{count == 1 ? noun : "#{noun}s"}"

      # The original takes taskStateOf(status, isError); the merged helper
      # also reads an error's reason (cancelled).
      def self.state_of(task)
        TASKS.task_state_of(task[:status], reason: task[:reason], is_error: task[:is_error] ? true : false)
      end

      def render?
        return list.any? if tray

        summary.running.positive? || summary.waiting.positive?
      end

      private

      def page_size = TASKS::TASK_PAGE_SIZE

      def list
        @list ||= Array(tasks).map { |task| task.to_h.deep_symbolize_keys }
      end

      def summary = @summary ||= self.class.summarize(list)

      def hidden_count = [ list.size - page_size, 0 ].max

      # The pill, its elapsed text the earliest running task's ticking clock.
      def pill(&block)
        render(Community::AssistantUiElementsAgentStatus::Component.new(
          state: self.class.summary_state(summary), label: self.class.summary_label(summary), elapsed: pill_clock
        ), &block)
      end

      def pill_clock
        return nil unless summary.running.positive? && summary.started_at

        clock(timing: { started_at: summary.started_at }, running: true, class: SURFACES::MONO).presence
      end

      def clock(timing:, running:, **options)
        # A fixed now stands for the end of a running task, so the merged
        # clock draws that elapsed time and does not tick.
        timing = timing.to_h.symbolize_keys.merge(completed_at: now) if now && running && timing.to_h.symbolize_keys[:completed_at].nil?
        render Community::AssistantUiElementsTask::Component.new(timing:, running:, **options)
      end

      def chevron
        render Poetry::Ui::Icon::Component.new(name: :"chevron-down", class: css(:chevron))
      end

      def trigger_attributes(wiring)
        Poetry::Core::HTML::Attributes.merged({ "type" => "button", "class" => css(:trigger) }, wiring).symbolize_keys
      end

      def item_attributes(task, index)
        attrs = { "data-state" => self.class.state_of(task), "style" => "padding-inline-start: #{0.625 + (task[:depth].to_i * 0.75)}rem" }
        attrs["hidden"] = true if index >= page_size
        element_attributes(:tray_item, attrs)
      end

      def more_row_attributes
        attrs = { "class" => "flex" }
        attrs["hidden"] = true if hidden_count.zero?
        attrs
      end

      # The task card's TaskStateIcon, from its icon table.
      def state_icon(state)
        icon, classes = CARD::STATE_ICONS[state]
        return element_tag(:span, "", class: CARD::WAITING_DOT, "aria-hidden": "true") unless icon

        render Poetry::Ui::Icon::Component.new(name: icon, class: classes, "aria-hidden": "true")
      end

      def task_running?(task) = %w[running requires-action].include?(task[:status].to_s)
    end
  end
end
