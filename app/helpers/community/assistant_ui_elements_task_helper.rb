# frozen_string_literal: true

module Community
  # Pure functions the assistant-ui task and subagent tool views use: the
  # view state of a tool call, the label and meta line drawn from its
  # arguments, and the elapsed-time text.
  #
  #   Community::AssistantUiElementsTaskHelper.task_state_of("error", reason: "cancelled") # => "cancelled"
  #   Community::AssistantUiElementsTaskHelper.format_elapsed(12_400) # => "12s"
  #
  # Singleton methods only, so Rails's `helper :all` adds nothing bare to
  # views. Statuses are the settled tool-call statuses: running,
  # requires-action, complete, error. A tool-call part carries
  # `timing: {started_at:, completed_at:}` in epoch milliseconds. The
  # ticking clock the original keeps in a hook is the
  # assistant_ui_elements_task component.
  #
  # Adapted from @assistant-ui/elements-task (MIT, Copyright (c) 2026
  # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
  module AssistantUiElementsTaskHelper
    TASK_PAGE_SIZE = 4
    LABEL_KEYS = %w[description task title name prompt query instructions].freeze
    META_KEYS = %w[subagent_type subagentType agent model].freeze

    # "working", "waiting", "cancelled", "failed" or "done".
    def self.task_state_of(status, reason: nil, is_error: false)
      case status.to_s
      when "running" then "working"
      when "requires-action" then "waiting"
      when "error" then reason.to_s == "cancelled" ? "cancelled" : "failed"
      else is_error ? "failed" : "done"
      end
    end

    # The first non-blank argument among the label keys, else the tool name.
    def self.task_label(tool_name, args)
      first_string(args, LABEL_KEYS) || tool_name
    end

    # The first non-blank argument among the meta keys, or nil.
    def self.task_meta(args)
      first_string(args, META_KEYS)
    end

    # "<1s", "4.2s" (tenths floored), "12s", "2m 5s".
    def self.format_elapsed(ms)
      return "<1s" if ms < 1000

      seconds = ms / 1000.0
      return format("%.1fs", (seconds * 10).floor / 10.0) if seconds < 10
      return "#{seconds.floor}s" if seconds < 60

      "#{(seconds / 60).floor}m #{(seconds % 60).floor}s"
    end

    # Milliseconds a task has run: completed - started once finished, now -
    # started while running, nil without timing or when idle.
    def self.elapsed_ms(timing, running:, now: (Time.now.to_f * 1000).to_i)
      started = fetch(timing, :started_at)
      return nil unless started

      completed = fetch(timing, :completed_at)
      return [ completed - started, 0 ].max if completed
      return nil unless running

      [ now - started, 0 ].max
    end

    def self.fetch(hash, key)
      return nil unless hash.respond_to?(:key?)

      hash[key.to_s] || hash[key.to_sym]
    end
    private_class_method :fetch

    def self.first_string(args, keys)
      keys.each do |key|
        value = fetch(args, key)
        return value.strip if value.is_a?(String) && !value.strip.empty?
      end
      nil
    end
    private_class_method :first_string
  end
end
