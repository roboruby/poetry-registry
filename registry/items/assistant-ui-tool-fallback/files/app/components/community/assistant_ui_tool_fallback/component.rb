# frozen_string_literal: true

module Community
  module AssistantUiToolFallback
    # The default renderer for a tool call that has no UI of its own: a
    # muted disclosure whose trigger reads "Used tool: <name>" (or Running,
    # Waiting on, Failed, Cancelled, or "Reply queued, not sent yet") with
    # a status icon and the run time, and whose panel shows the error or
    # cancel reason, the arguments, the approval controls and the result.
    # A call that waits on the person opens by default and offers the
    # request's options (Allow, Always allow, Deny, custom answers, a
    # confirm step, a note), its questions, or a plain Allow and Deny; once
    # settled the request reads as a past-tense receipt. Every decision and
    # answer is a form posting to the URL the host passes.
    #
    # The run time is timing: {started_at:, completed_at:} (epoch ms), the
    # original's, or elapsed_ms:; while the call runs with a start and no
    # end, the controller on the trigger ticks it every second. Across a
    # Turbo Stream re-render the controller carries focus as the original
    # does: from the pending controls to the receipt of the decision, to
    # the new controls while the call still waits, and to the trigger when
    # the controls are gone with no receipt and focus was lost.
    #
    # The part is a hash, symbol or string keys:
    #   { id:, type: "tool-call", tool_call_id:, tool_name:, args:, args_text:, result:, is_error:,
    #     status: "running" | "requires-action" | "complete" | "error", reason:, error:, elapsed_ms:, timing:,
    #     response_delivery_status:, interrupt:, approval: }
    # With an id: the root is "part_<id>" with data-status, so a Turbo
    # Stream replaces it as the server moves the call on.
    #
    # Adapted from assistant-ui's tool-fallback (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example One tool call in an assistant message
    #   <%= assistant_ui_tool_fallback(part: part, approval_url: tool_call_approval_path(part[:tool_call_id])) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_tool_fallback

      LABELS = { "running" => "Running tool", "requires-action" => "Waiting on tool", "complete" => "Used tool" }.freeze
      ICONS = { "running" => :loader, "requires-action" => :"circle-alert", "error" => :"circle-x", "complete" => :check }.freeze
      OPTION_LABELS = { "allow-once" => "Allow", "allow-always" => "Always allow",
                        "reject-once" => "Deny", "reject-always" => "Always deny" }.freeze
      QUESTION_DISPLAYS = %w[select text questions].freeze
      RECEIPT_ICONS = { "allowed" => :check, "refused" => :"circle-x", "closed" => :"circle-minus" }.freeze

      AGENT_RULES = [
        "part: is a tool-call part hash, symbol or string keys; status is \"running\", \"requires-action\", \"complete\" " \
        "or \"error\" (reason: \"cancelled\" reads as cancelled, error: is the message); the run time is timing: " \
        "{started_at:, completed_at:} in epoch ms (ticking while the call runs, unless now: fixes the clock), or elapsed_ms:.",
        "approval: {id:, prompt:, display:, dismissible:, allow_freeform:, options: [{id:, kind:, label:, description:, " \
        "confirm:, grants:}], questions: [...]} renders the controls; approved:/resolution: settle it into a receipt.",
        "Decisions post to approval_url:, answers (questions, text) to answer_url: (defaults to approval_url:), as " \
        "approval[...] params with approval[tool_call_id]; with neither URL only the prompt shows."
      ].freeze

      use_stimulus do
        on :approval do
          controller(:"community--assistant-ui-tool-fallback") { register }
        end
        on :trigger do
          controller :"community--assistant-ui-tool-fallback" do
            register
            value :started_at, from: :ticking_started_at, if: :ticking?
          end
        end
      end

      option :part, ActiveModel::Type::Value.new, required: true, doc: "The tool-call part, a hash with symbol or string keys."
      option :open, ActiveModel::Type::Value.new,
             doc: "Server-renders the panel open or closed; by default it opens while the call requires action."
      option :approval_url, :string, doc: "Where a decision posts (Allow, Deny, an option, a note, Dismiss)."
      option :answer_url, :string, doc: "Where answers post (questions, a typed answer); defaults to approval_url:."
      option :approval_error, :string, doc: "A message shown under the controls when the host refused the last response."
      option :now, :integer,
             doc: "The time a running call's run time is measured against, in epoch ms; set, it renders that text and does not tick (defaults to the clock)."

      part "assistant-ui-tool-fallback", "The disclosure root; \"part_<id>\" when the part has an id",
           states: { "data-status" => { condition: "the call's status", values: %w[running requires-action complete error] } }
      part "assistant-ui-tool-fallback-trigger", "The status line that opens the panel (the Collapsible's trigger)"
      part "assistant-ui-tool-fallback-duration", "The run time; ticks every second while the call runs with timing: and no now:"
      part "assistant-ui-tool-fallback-error", "The error or cancel reason"
      part "assistant-ui-tool-fallback-args", "The arguments, pretty-printed"
      part "assistant-ui-tool-fallback-approval", "The pending request's controls",
           states: { "data-mode" => { condition: "what the request asks", values: %w[prompt questions options question decide] } }
      part "assistant-ui-tool-fallback-confirm", "An option's confirm step, shown in place of the options"
      part "assistant-ui-tool-fallback-receipt", "The settled request",
           states: { "data-outcome" => { condition: "how it settled", values: %w[allowed refused closed] } }
      part "assistant-ui-tool-fallback-result", "The result, pretty-printed"

      def root_attributes
        attrs = {}
        if tool[:id].present?
          attrs["id"] = dom_base
          attrs["data-status"] = status
        end
        super(attrs)
      end

      private

      def tool = @tool ||= part.to_h.with_indifferent_access

      def status = tool[:status].presence&.to_s || "complete"

      def requires_action? = status == "requires-action"

      def running? = status == "running"

      def cancelled? = status == "error" && tool[:reason].to_s == "cancelled"

      def open? = open.nil? ? requires_action? : ActiveModel::Type::Boolean.new.cast(open)

      def dom_base = @dom_base ||= tool[:id].present? ? "part_#{tool[:id]}" : poetry_instance_id("assistant-ui-tool-fallback")

      def tool_name = tool[:tool_name].to_s

      # What the status line reads: a finished call whose result is an error
      # (is_error) reads as failed there. The root's data-status and the
      # panel keep the status the host sent.
      def header_status = status == "complete" && ActiveModel::Type::Boolean.new.cast(tool[:is_error]) ? "error" : status

      def label
        return tr(:queued, "Reply queued, not sent yet") if tool[:response_delivery_status].to_s == "queued"
        return (cancelled? ? tr(:cancelled, "Cancelled tool") : tr(:failed, "Failed tool")) if header_status == "error"

        tr(status.tr("-", "_"), LABELS.fetch(status, "Used tool"))
      end

      def status_icon = ICONS.fetch(header_status, :check)

      def label_class
        return css(:label_running) if running?

        cancelled? ? css(:label_cancelled) : css(:label)
      end

      def timing = @timing ||= tool[:timing].respond_to?(:to_h) ? tool[:timing].to_h.with_indifferent_access : {}

      def started_at = timing[:started_at].is_a?(Numeric) ? timing[:started_at] : nil

      def completed_at = timing[:completed_at].is_a?(Numeric) ? timing[:completed_at] : nil

      # useToolCallElapsed: a finished timing's span, or a running call's
      # time so far; else elapsed_ms: as given.
      def elapsed
        if started_at
          return [ completed_at - started_at, 0 ].max if completed_at
          return [ (now || (Time.now.to_r * 1000).to_i) - started_at, 0 ].max if running?
        end
        tool[:elapsed_ms]
      end

      def ticking? = started_at.present? && completed_at.nil? && running? && now.nil?

      def ticking_started_at = started_at

      # formatToolDuration: <1s, 4.2s, 12s, 2m 5s.
      def duration
        ms = elapsed
        return if ms.nil?

        ms = ms.to_f
        return "<1s" if ms < 1000

        seconds = ms / 1000
        return format("%.1fs", (seconds * 10).floor / 10.0) if seconds < 10
        return "#{seconds.floor}s" if seconds < 60

        "#{(seconds / 60).floor}m #{(seconds % 60).floor}s"
      end

      def args_text
        return tool[:args_text].to_s if tool[:args_text].present?
        return if tool[:args].nil?

        tool[:args].is_a?(String) ? tool[:args] : JSON.pretty_generate(tool[:args])
      end

      def result? = !tool[:result].nil?

      def result_text = format_value(tool[:result], pretty: true)

      def error_text
        return unless status == "error" && !tool[:error].nil?

        format_value(tool[:error]).presence
      end

      # formatUnknownValue: a string as it is, anything else as JSON.
      def format_value(value, pretty: false)
        return value if value.is_a?(String)

        plain = value.respond_to?(:to_hash) ? value.to_hash : value
        pretty && (plain.is_a?(Hash) || plain.is_a?(Array)) ? JSON.pretty_generate(plain) : plain.to_json
      rescue StandardError
        value.to_s
      end

      # -- the approval

      def approval = @approval ||= tool[:approval].is_a?(Hash) ? tool[:approval].to_h.with_indifferent_access : nil

      def settled? = approval.present? && (!approval[:approved].nil? || !approval[:resolution].nil?)

      def question? = approval.present? && QUESTION_DISPLAYS.include?(approval[:display].to_s)

      def offers_interrupt_action?
        !requires_action? || tool[:reason].to_s != "interrupt" || approval.present? || tool[:interrupt].present?
      end

      def render_approval? = approval.present? || (requires_action? && offers_interrupt_action?)

      def decision_url = approval_url.presence || answer_url.presence

      def reply_url = answer_url.presence || approval_url.presence

      # What the pending request renders, in the original's order of cases.
      def approval_mode
        @approval_mode ||=
          if settled? then :receipt
          elsif (approval.present? && !requires_action?) || !offers_interrupt_action? then nil
          elsif decision_url.nil? then approval&.dig(:prompt).present? ? :prompt : nil
          elsif approval&.dig(:display).to_s == "questions" then :questions
          elsif declared_options.any? then :options
          elsif question? then :question
          else :decide
          end
      end

      def form_url = %i[questions question].include?(approval_mode) ? reply_url : decision_url

      def prompt = approval&.dig(:prompt).presence&.to_s

      def declared_options = @declared_options ||= Array(approval&.dig(:options)).map { _1.to_h.with_indifferent_access }

      # toolApprovalAcceptsText: a text request, or one that allows a typed answer.
      def accepts_text? = approval.present? && (approval[:display].to_s == "text" || approval[:allow_freeform] == true)

      def dismissible? = question? && approval[:dismissible] == true

      def known_kind?(kind) = OPTION_LABELS.key?(kind.to_s)

      def allow_kind?(kind) = %w[allow-once allow-always].include?(kind.to_s)

      def option_label(option) = (option[:label].presence || OPTION_LABELS[option[:kind].to_s] || option[:id]).to_s

      # Allow options, then custom answers, then the refusals.
      def ordered_options
        allow = declared_options.select { allow_kind?(_1[:kind]) }
        custom = declared_options.reject { known_kind?(_1[:kind]) }
        reject = declared_options.select { known_kind?(_1[:kind]) && !allow_kind?(_1[:kind]) }
        [ allow + custom + reject, allow.first, reject.empty? ]
      end

      def confirm_options = declared_options.select { _1[:confirm].present? }

      def confirm_title(option)
        meta = option[:confirm].is_a?(Hash) ? option[:confirm] : {}
        meta[:title].presence || "#{option_label(option)}?"
      end

      def confirm_description(option)
        meta = option[:confirm].is_a?(Hash) ? option[:confirm] : {}
        meta[:description].presence || option[:description].presence
      end

      def questions = Array(approval&.dig(:questions)).map { _1.to_h.with_indifferent_access }

      def question_accepts_text?(question) = Array(question[:options]).empty? || question[:allow_freeform] == true

      def described?(options) = Array(options).any? { _1.to_h.with_indifferent_access[:description].present? }

      def dismiss_form_id = "#{dom_base}-dismiss"

      def hidden_ids
        safe_join([
          hidden_field_tag("approval[tool_call_id]", tool[:tool_call_id].presence || tool[:id], id: nil),
          (hidden_field_tag("approval[id]", approval[:id], id: nil) if approval&.dig(:id).present?)
        ].compact)
      end

      # -- the receipt

      def receipt
        @receipt ||=
          if !approval[:resolution].nil?
            { outcome: "closed", label: approval[:resolution].to_s == "cancelled" ? tr(:receipt_cancelled, "Cancelled before a decision") : tr(:receipt_expired, "Expired before a decision") }
          else
            chosen = declared_options.find { _1[:id].to_s == approval[:option_id].to_s } unless approval[:option_id].nil?
            option = chosen ? option_label(chosen) : approval[:option_id]&.to_s
            answered = question? || (chosen.present? && !known_kind?(chosen[:kind]))
            automatic = approval[:is_automatic] ? " #{tr(:automatically, "automatically")}" : ""
            if approval[:approved]
              { outcome: "allowed", label: "#{answered ? tr(:answered, "Answered") : tr(:allowed, "Allowed")}#{automatic}", option: option }
            else
              { outcome: "refused", label: "#{answered ? tr(:dismissed, "Dismissed") : tr(:denied, "Denied")}#{automatic}", option: option }
            end
          end
      end

      def receipt_answers
        answers = approval[:answers]
        return [] unless answers.is_a?(Hash)

        questions.filter_map do |question|
          answer = answers[question[:id]].is_a?(Hash) ? answers[question[:id]] : {}
          options = Array(question[:options]).map { _1.to_h.with_indifferent_access }
          labels = Array(answer[:option_ids]).map { |id| options.find { _1[:id].to_s == id.to_s }&.dig(:label) || id.to_s }
          labels << answer[:text].to_s if answer[:text].to_s.strip.present?
          [ question[:header].presence || question[:prompt], labels.join(", ") ] if labels.any?
        end
      end

      def receipt_notes = [ approval[:text], approval[:reason] ].select { _1.is_a?(String) && _1.present? }.uniq

      def tr(key, default) = t("community.assistant_ui_tool_fallback.#{key}", default: default)

      def icon(name, element, **attrs) = render(Poetry::Ui::Icon::Component.new(name: name, class: css(element), **attrs))

      def action_button(label = nil, variant: :outline, element: :pressable, **attrs, &block)
        render(Poetry::Ui::Button::Component.new(size: :sm, variant: variant, class: css(element), **attrs)) do
          block ? capture(&block) : label
        end
      end
    end
  end
end
