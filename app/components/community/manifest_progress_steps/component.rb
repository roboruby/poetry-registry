# frozen_string_literal: true

module Community
  module ManifestProgressSteps
    # A progress tracker of sequential steps. A completed step is a filled
    # disc with a check, the current one a heavy ring with a medium label,
    # a pending one a thin faded ring with a muted label. Steps sit in a
    # row from the small breakpoint up, joined by short rules, and stack on
    # a phone.
    #
    # Adapted from manifest-ui's progress-steps (MIT, Copyright (c) 2026
    # MNFST, Inc), https://github.com/mnfst/manifest-ui.
    #
    # @example A checkout trail
    #   <%= manifest_progress_steps(steps: [
    #         { label: "Cart", status: "completed" },
    #         { label: "Shipping", status: "current" },
    #         { label: "Payment" }]) %>
    class Component < Poetry::Core::Component
      helper :manifest_progress_steps

      DEMO = [
        { label: "Cart", status: "completed" },
        { label: "Shipping", status: "current" },
        { label: "Payment", status: "pending" },
        { label: "Confirm", status: "pending" }
      ].freeze

      AGENT_RULES = [
        "steps: is a list of { label:, status: } hashes; status is completed, current or pending (default). With no steps: the checkout trail shows.",
        "Display only: there is no behaviour, the host decides each step's status."
      ].freeze

      option :steps, ActiveModel::Type::Value.new, doc: "The steps as a list of { label:, status: } hashes."

      part "manifest-progress-steps", "The card holding the steps"
      part "manifest-progress-steps-step", "One step, data-status completed, current or pending"

      private

      def rows
        @rows ||= Array(steps.nil? ? DEMO : steps).map do |row|
          row = row.to_h.with_indifferent_access
          status = row[:status].to_s
          status = "pending" unless %w[completed current pending].include?(status)
          { label: row[:label], status: status }
        end
      end
    end
  end
end
