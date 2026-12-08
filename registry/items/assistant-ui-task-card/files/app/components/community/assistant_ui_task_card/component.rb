# frozen_string_literal: true

module Community
  module AssistantUiTaskCard
    # A runtime task: a tool-call part that carries messages:, the nested
    # transcript of a sub-agent, drawn as the elements task card with its
    # state, label, meta, ticking elapsed time, approval controls, error and
    # result. Each transcript message shows its role (instruction, agent,
    # system) and its parts: text as Markdown, a nested tool call as another
    # task card when it carries messages, else as the tool fallback.
    #
    # Pass part: for one task, or parts: for a group of task parts: a group
    # of one renders that task alone; a larger group reads "5 tasks ·
    # 1 running · 1 waiting · 1 failed", shows the first TASK_PAGE_SIZE lanes
    # and a "Show N more" button that reveals the next page in the browser.
    #
    # A task part is a hash, symbol or string keys:
    #   { id:, type: "tool-call", tool_call_id:, tool_name:, args:, result:, is_error:,
    #     status: "running" | "requires-action" | "complete" | "error", reason:, error:,
    #     timing: { started_at:, completed_at: }, approval:, interrupt:,
    #     messages: [{ id:, role: "user" | "assistant" | "system", parts: [...] }] }
    # With an id: a task's root is "part_<id>" with data-status, so a Turbo
    # Stream replaces it as the task moves on.
    #
    # Adapted from @assistant-ui/task-card (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A group of sub-agent tasks in an assistant message
    #   <%= assistant_ui_task_card(parts: message[:parts].select { _1[:messages] }, approval_url: approvals_path) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_task_card

      CONTROLLER = :"community--assistant-ui-task-card"
      TASK = Community::AssistantUiElementsTaskHelper
      SURFACES = Community::AssistantUiElementsSurfacesHelper
      ROLE_LABELS = { "user" => "instruction", "assistant" => "agent", "system" => "system" }.freeze
      OPTION_LABELS = { "allow-once" => "Allow", "allow-always" => "Always allow",
                        "reject-once" => "Deny", "reject-always" => "Always deny" }.freeze

      AGENT_RULES = [
        "part: is one task (a tool-call part with messages:); parts: is a group of them. Pass one or the other.",
        "status is \"running\", \"requires-action\", \"complete\" or \"error\" (reason: \"cancelled\", error: the message); " \
        "timing: is {started_at:, completed_at:} in epoch ms and ticks while the task runs or waits, unless now: (epoch ms) fixes the time it is measured against.",
        "A pending approval posts to approval_url: as approval[tool_call_id], approval[id] and approval[option_id] " \
        "or approval[approved]; can_answer: false (the thread cannot answer tool calls) leaves only the prompt.",
        "A waiting task shows its arguments (args_text:, else args: as JSON) above the approval, in a box that scrolls past 12rem, unless can_answer: is false."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register if: :controlled?
            value :page, from: :page_size, if: :paged?
            action :morphed, on: "turbo:morph-element", if: :controlled?
          end
        end
        on :group_lane do
          controller(CONTROLLER) { target :lane, if: :paged? }
        end
        on :group_more do
          controller CONTROLLER do
            target :more
            action :more, on: :click
          end
        end
      end

      option :part, ActiveModel::Type::Value.new, doc: "One task: a tool-call part with messages:, symbol or string keys."
      option :parts, ActiveModel::Type::Value.new, doc: "A group of task parts; a group of one renders that task alone."
      option :approval_url, :string, doc: "Where a waiting task's decision posts (passed to nested tool fallbacks too)."
      option :answer_url, :string, doc: "Where a nested tool fallback's answers post; defaults to approval_url:."
      option :can_answer, :boolean, default: true,
             doc: "The thread can answer tool calls (the original's answerToolCall capability); false shows only the prompt."
      option :now, :integer,
             doc: "The time to measure a running task's elapsed time against, in epoch ms; set, the clock renders that text and does not tick (defaults to the clock)."

      part "assistant-ui-task-card", "The root: one task (\"part_<id>\" with data-status) or a group",
           states: { "data-status" => { condition: "a single task's status", values: %w[running requires-action complete error] } }
      part "assistant-ui-task-card-group", "The group: summary, lanes and Show more"
      part "assistant-ui-task-card-group-summary", "The group's counts line"
      part "assistant-ui-task-card-group-lane", "One task in the group, hidden past the shown page"
      part "assistant-ui-task-card-group-more", "Show N more"
      part "assistant-ui-task-card-transcript-message", "A transcript message",
           states: { "data-role" => { condition: "the message's role", values: %w[user assistant system] } }
      part "assistant-ui-task-card-role", "The message's role label"
      part "assistant-ui-task-card-error", "A failed task's error"
      part "assistant-ui-task-card-args", "A waiting task's arguments above the approval: a named region that scrolls and takes focus"
      part "assistant-ui-task-card-approval", "A waiting task's prompt and decision controls"
      part "assistant-ui-task-card-choices", "The prompt and the decision buttons, hidden while an option's confirm step shows"
      part "assistant-ui-task-card-confirm", "An option's confirm step (title, description, grants, Confirm and Back), shown in place of the choices"
      part "assistant-ui-task-card-result", "The task's result"

      def render? = group.any? || task.present?

      def root_attributes
        attrs = {}
        if group?
          attrs["data-kind"] = "group"
        else
          attrs["data-kind"] = "task"
          attrs["id"] = "part_#{task[:id]}" if task[:id].present?
          attrs["data-status"] = status
        end
        super(attrs)
      end

      private

      def group = @group ||= Array(parts).map { _1.to_h.with_indifferent_access }

      def group? = group.size > 1

      def task
        @task ||= if part.present? then part.to_h.with_indifferent_access
        elsif group.size == 1 then group.first
        end
      end

      def page_size = TASK::TASK_PAGE_SIZE

      def paged? = group? && group.size > page_size

      # The controller runs for a paged group, or a task whose decision has
      # an option to confirm.
      def controlled? = paged? || confirming?

      def lane_attributes(index)
        attrs = {}
        attrs["hidden"] = true if index >= page_size
        element_attributes(:group_lane, attrs)
      end

      def more_label = "Show #{[ group.size - page_size, page_size ].min} more"

      def summary
        running = group.count { _1[:status].to_s == "running" }
        waiting = group.count { _1[:status].to_s == "requires-action" }
        failed = group.count { state_of(_1) == "failed" }
        [ "#{group.size} tasks", ("#{running} running" if running.positive?),
          ("#{waiting} waiting" if waiting.positive?), ("#{failed} failed" if failed.positive?) ].compact.join(" · ")
      end

      def lane(lane_part)
        render self.class.new(part: lane_part, approval_url:, answer_url:, can_answer:, now:)
      end

      # -- one task

      def status = task[:status].presence&.to_s || "complete"

      def state_of(tool) = TASK.task_state_of(tool[:status], reason: tool[:reason], is_error: tool[:is_error] == true)

      def clock_running? = %w[running requires-action].include?(status)

      # useTaskElapsed: the clock component ticks while the task runs or
      # waits; a finished task's time is plain text.
      def elapsed
        ms = TASK.elapsed_ms(task[:timing], running: clock_running?)
        return if ms.nil?

        timing = task[:timing].to_h.with_indifferent_access
        if clock_running? && timing[:completed_at].nil? && now
          TASK.format_elapsed(TASK.elapsed_ms(timing, running: true, now:))
        elsif clock_running? && timing[:completed_at].nil?
          render(Community::AssistantUiElementsTask::Component.new(timing: timing, running: true, class: "text-[11px]"))
        else
          TASK.format_elapsed(ms)
        end
      end

      def card_options
        { label: TASK.task_label(task[:tool_name], task[:args]).to_s, meta: TASK.task_meta(task[:args]),
          state: state_of(task), elapsed: elapsed.presence }
      end

      def messages = Array(task[:messages]).map { _1.to_h.with_indifferent_access }

      def message_attributes(message)
        attrs = { "data-role" => message[:role].to_s }
        attrs["id"] = "message_#{message[:id]}" if message[:id].present?
        element_attributes(:transcript_message, attrs)
      end

      def role_label(message) = ROLE_LABELS.fetch(message[:role].to_s, message[:role].to_s)

      def message_parts(message) = Array(message[:parts]).map { _1.to_h.with_indifferent_access }

      def nested_part(nested)
        case nested[:type].to_s
        when "text"
          render Community::AssistantUiMarkdownText::Component.new(part: nested)
        when "tool-call"
          if nested.key?(:messages)
            render self.class.new(part: nested, approval_url:, answer_url:, can_answer:, now:)
          else
            render Community::AssistantUiToolFallback::Component.new(part: nested, approval_url:, answer_url:)
          end
        end
      end

      def show_error? = status == "error" && !task[:error].nil?

      def cancelled? = status == "error" && task[:reason].to_s == "cancelled"

      def result? = !task[:result].nil?

      def result_string? = task[:result].is_a?(String)

      # formatUnknownValue(result, 2): a string as it is, anything else as JSON.
      def format_value(value, pretty: false)
        return value if value.is_a?(String)

        plain = value.respond_to?(:to_hash) ? value.to_hash : value
        pretty && (plain.is_a?(Hash) || plain.is_a?(Array)) ? JSON.pretty_generate(plain) : plain.to_json
      rescue StandardError
        value.to_s
      end

      # -- the approval (ToolFallbackApproval's options and plain Allow/Deny)

      def approval = @approval ||= task[:approval].is_a?(Hash) ? task[:approval].to_h.with_indifferent_access : nil

      def approval_pending? = approval.nil? || (approval[:approved].nil? && approval[:resolution].nil?)

      def offers_interrupt_action?
        status != "requires-action" || task[:reason].to_s != "interrupt" || approval.present? || task[:interrupt].present?
      end

      def prompt = approval&.dig(:prompt).presence&.to_s

      # What is being allowed: the call's arguments as the tool fallback
      # prints them.
      def args_text
        return task[:args_text].to_s if task[:args_text].present?
        return if task[:args].nil?

        task[:args].is_a?(String) ? task[:args] : JSON.pretty_generate(task[:args])
      end

      def actions?
        status == "requires-action" && approval_pending? && offers_interrupt_action? && (can_answer || prompt.present?)
      end

      def decide? = can_answer && approval_url.present?

      def ordered_options
        options = Array(approval&.dig(:options)).map { _1.to_h.with_indifferent_access }
        allow = options.select { %w[allow-once allow-always].include?(_1[:kind].to_s) }
        refuse = options.select { %w[reject-once reject-always].include?(_1[:kind].to_s) }
        custom = options - allow - refuse
        [ allow + custom + refuse, allow.first || options.first ]
      end

      def option_label(option) = (option[:label].presence || OPTION_LABELS[option[:kind].to_s] || option[:id]).to_s

      def hidden_ids
        safe_join([
          hidden_field_tag("approval[tool_call_id]", task[:tool_call_id].presence || task[:id], id: nil),
          (hidden_field_tag("approval[id]", approval[:id], id: nil) if approval&.dig(:id).present?)
        ].compact)
      end

      def decision_button(label, primary:, type: :submit, **attrs)
        render(Poetry::Ui::Button::Component.new(size: :sm, variant: primary ? :default : :outline, type: type,
                                                 class: css(:pressable), **attrs)) { label }
      end

      # -- the confirm step (ToolFallbackApproval's): an option with
      # confirm: true or {title:, description:} opens it instead of posting;
      # Confirm posts the option, Back returns to the choices.

      def confirm_options
        return [] unless !group? && actions? && decide?

        Array(approval&.dig(:options)).map { _1.to_h.with_indifferent_access }.select { _1[:confirm].present? }
      end

      def confirming? = confirm_options.any?

      # Still a submit button, so the option posts as before where the
      # controller is not running; the controller stops it and opens the step.
      def opener_attributes(option)
        return {} unless option[:confirm].present?

        { data: { action: "#{CONTROLLER}#confirm", option: option[:id], "#{CONTROLLER}-target": "opener" } }
      end

      def confirm_title(option)
        meta = option[:confirm].is_a?(Hash) ? option[:confirm].to_h.with_indifferent_access : {}
        meta[:title].presence || "#{option_label(option)}?"
      end

      def confirm_description(option)
        meta = option[:confirm].is_a?(Hash) ? option[:confirm].to_h.with_indifferent_access : {}
        meta[:description].presence || option[:description].presence
      end
    end
  end
end
