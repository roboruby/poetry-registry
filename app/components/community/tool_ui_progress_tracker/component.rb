# frozen_string_literal: true

module Community
  module ToolUiProgressTracker
    # Status feedback for a multi-step operation: a card with an elapsed-time
    # badge over a list of steps joined by a connector line, each marked
    # pending, in progress (a spinner and a shimmering label), completed or
    # failed. The current step is tinted, and an active or failed step opens
    # its description. With choice: the card becomes a receipt, a summary line
    # toned by the outcome over the finished steps.
    #
    # Adapted from tool-ui's progress-tracker (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A deploy in flight
    #   <%= tool_ui_progress_tracker(id: "deploy", elapsed_time: 4200, steps: [
    #         { id: "build", label: "Build", status: "completed" },
    #         { id: "ship", label: "Ship", status: "in-progress", description: "Pushing the image." }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_progress_tracker

      STATUSES = %w[pending in-progress completed failed].freeze
      OUTCOMES = %w[success partial failed cancelled].freeze

      AGENT_RULES = [
        "steps: is an array of hashes with id:, label:, status: (pending, in-progress, completed or failed) and an optional description:.",
        "choice: { outcome:, summary: } switches to the receipt; outcome is success, partial, failed or cancelled."
      ].freeze

      option :id, :string, required: true, doc: "A stable id for the payload, stamped as data-tool-ui-id."
      option :steps, ActiveModel::Type::Value.new, required: true,
                     doc: "The steps: an array of hashes with id:, label:, status: and an optional description:."
      option :elapsed_time, :integer, doc: "Milliseconds elapsed; shown as a badge when above zero."
      option :choice, ActiveModel::Type::Value.new,
                      doc: "A receipt: { outcome:, summary: }. When set the card renders as a receipt."

      validate :statuses_known
      validate :outcome_known

      part "tool-ui-progress-tracker", "The root holding the card"
      part "tool-ui-progress-tracker-step", "One step row", states: { "data-status" => "pending, in-progress, completed or failed" }

      def root_attributes
        attrs = { "data-tool-ui-id" => id, role: "status", "aria-label" => (receipt? ? receipt[:summary] : nil),
                  "data-receipt" => (receipt? ? "true" : nil) }
        attrs["aria-live"] = "polite" unless receipt?
        attrs["aria-busy"] = busy?.to_s unless receipt?
        super(attrs.compact)
      end

      private

      def items
        @items ||= Array(steps).map do |step|
          step = step.to_h.transform_keys(&:to_sym)
          { id: step[:id].to_s, label: step[:label].to_s, status: step[:status].to_s, description: step[:description].presence }
        end
      end

      def receipt
        @receipt ||= choice && choice.to_h.transform_keys(&:to_sym).transform_values(&:to_s)
      end

      def receipt? = receipt.present?

      def busy? = items.any? { _1[:status] == "in-progress" }

      def current_step_id
        (items.find { _1[:status] == "in-progress" } || items.find { _1[:status] == "failed" } ||
          items.find { _1[:status] == "pending" })&.dig(:id)
      end

      def receipt_icon = receipt[:outcome] == "success" ? :check : (receipt[:outcome] == "cancelled" ? :x : :"circle-alert")

      def receipt_tone
        css({ "success" => :tone_success, "partial" => :tone_partial, "failed" => :tone_failed }.fetch(receipt[:outcome], :tone_muted))
      end

      def elapsed_seconds = (elapsed_time.to_f.clamp(0, Float::INFINITY) / 100).round / 10.0

      def elapsed_label
        secs = elapsed_seconds
        return format("%.1fs", secs) if secs < 60

        whole = secs.floor
        "#{whole / 60}m #{whole % 60}s"
      end

      def elapsed_datetime
        secs = elapsed_seconds
        return "PT#{secs.to_s.sub(/\.0\z/, "")}S" if secs < 60

        whole = secs.floor
        h, m, s = whole / 3600, whole % 3600 / 60, whole % 60
        return "PT0S" if h + m + s == 0

        "PT#{"#{h}H" if h > 0}#{"#{m}M" if m > 0}#{"#{s}S" if s > 0}"
      end

      def show_elapsed? = elapsed_time.to_i > 0

      def label_class(status)
        css(status == "pending" ? :label_pending : (status == "in-progress" ? :label_active : :label))
      end

      def statuses_known
        unknown = items.map { _1[:status] } - STATUSES
        errors.add(:steps, "has unknown statuses: #{unknown.uniq.join(", ")}") if unknown.any?
        dup = items.map { _1[:id] }.tally.select { |_, n| n > 1 }.keys
        errors.add(:steps, "has duplicate ids: #{dup.join(", ")}") if dup.any?
      end

      def outcome_known
        errors.add(:choice, "has an unknown outcome") if receipt? && !OUTCOMES.include?(receipt[:outcome])
      end
    end
  end
end
