# frozen_string_literal: true

module Community
  module AssistantUiElementsJobProgress
    # A long job's progress card: a state icon, the title, the eta (or the
    # elapsed time once it ends), an optional cancel button, a weighted
    # progress bar, the stage names with the current stage's description and
    # an outcome summary. The host owns the job and sends a new card through
    # a Turbo Stream as it advances; the bar width eases to the new value,
    # on a morph by its transition and on a replace by the controller,
    # which starts the new card's bar at the width the card with its id
    # showed.
    #
    # Adapted from assistant-ui's elements-job-progress (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_job_progress(title: "Index the archive", stages: [{ name: "fetch", weight: 1 }, { name: "embed", weight: 3 }], stage_index: 1, stage_progress: 0.4, eta: "~2m left", cancel_url: "/jobs/9/cancel") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_job_progress

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper
      CONTROLLER = :"community--assistant-ui-elements-job-progress"
      STATUSES = %w[success partial failed cancelled].freeze

      JOB_RULES = [
        "stages: is a list of { name:, weight:, description: }; the bar is the weighted share of all stages.",
        "stage_index: counts finished stages; at or past the last stage the job is done.",
        "outcome: { status:, summary: } ends the job; its status is success, partial, failed or cancelled.",
        "The cancel button shows only while the job runs and cancel_url: is given; it posts to that url.",
        "elapsed_ms: replaces the eta once the job has ended.",
        "Give the card an id: and replace or morph it by that id; the bar eases from the width it showed."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
          end
        end
      end

      option :title, :string, required: true, doc: "The job's name."
      option :stages, ActiveModel::Type::Value.new, default: [], doc: "List of { name:, weight:, description: }."
      option :stage_index, ActiveModel::Type::Value.new, default: 0, doc: "How many stages are finished."
      option :stage_progress, ActiveModel::Type::Value.new, default: 0, doc: "0 to 1 within the current stage."
      option :eta, :string, default: "", doc: "Time left, shown while the job runs."
      option :cancel_url, :string, doc: "The route the cancel button posts to; absent hides the button."
      option :outcome, ActiveModel::Type::Value.new, doc: "{ status:, summary: } once the job has ended."
      option :elapsed_ms, ActiveModel::Type::Value.new, doc: "How long the job took, shown once it has ended."

      part "assistant-ui-elements-job-progress", "The card root",
           states: { "data-state" => { condition: "the job's state", values: %w[running done success partial failed cancelled] } }
      part "assistant-ui-elements-job-progress-icon", "The state icon"
      part "assistant-ui-elements-job-progress-title", "The job title"
      part "assistant-ui-elements-job-progress-meta", "The eta, elapsed time or status word"
      part "assistant-ui-elements-job-progress-cancel", "The cancel button"
      part "assistant-ui-elements-job-progress-bar", "The progress track"
      part "assistant-ui-elements-job-progress-fill", "The progress fill"
      part "assistant-ui-elements-job-progress-stages", "The stage names"
      part "assistant-ui-elements-job-progress-stage", "One stage name; data-current marks the current one"
      part "assistant-ui-elements-job-progress-description", "The current stage's description"
      part "assistant-ui-elements-job-progress-summary", "The outcome summary"
      part "assistant-ui-elements-job-progress-announcement", "The screen reader status"

      def root_attributes
        super({ "data-state" => state })
      end

      private

      def stage_list = Array(stages).map { |s| s.to_h.symbolize_keys }

      def outcome_hash = outcome.present? ? outcome.to_h.symbolize_keys : nil

      def outcome_status = outcome_hash && outcome_hash[:status].to_s

      def stage = @stage ||= RANGE.progress_of(stage_index, stage_list.length)

      def progress = RANGE.clamp(stage_progress, 0, 1)

      def total_weight
        sum = stage_list.sum { |s| s[:weight].to_f }
        sum.zero? ? 1 : sum
      end

      def completed = RANGE.take(stage_list, stage).sum { |s| s[:weight].to_f }

      def current = stage_list[stage]

      def overall
        RANGE.pct(completed + (current ? current[:weight].to_f * progress : 0), total_weight)
      end

      def finished? = stage >= stage_list.length

      def running? = !finished? && outcome_hash.nil?

      def state = outcome_status || (finished? ? "done" : "running")

      def status_word = outcome_status == "success" ? "done" : (outcome_status || "done")

      def progress_percent = outcome_status == "success" ? 100 : overall

      def width = "#{format_number(progress_percent)}%"

      def format_number(value)
        value = value.to_f
        value == value.to_i ? value.to_i.to_s : value.round(4).to_s
      end

      def announced_value = RANGE.announced(progress_percent)

      # formatElapsed: Math.round is half up; a non-finite value counts as 0.
      def elapsed
        return nil if running? || elapsed_ms.nil?

        ms = elapsed_ms.is_a?(Numeric) && elapsed_ms.to_f.finite? ? elapsed_ms / 1000.0 : 0
        seconds = [ 0, (ms + 0.5).floor ].max
        minutes, remainder = seconds.divmod(60)
        label = if minutes.zero? then "#{seconds}s"
        elsif remainder.zero? then "#{minutes}m"
        else "#{minutes}m #{remainder}s"
        end
        { date_time: "PT#{seconds}S", label: label }
      end

      def announcement
        if outcome_hash
          word = { "success" => "done", "partial" => "partly done" }.fetch(outcome_status, outcome_status)
          "Job #{word}"
        elsif current
          "Current stage: #{current[:name]}"
        elsif finished?
          "Job done"
        else
          "Job running"
        end
      end

      def icon_name
        case outcome_status
        when "partial" then :"circle-alert"
        when "failed" then :x
        when "cancelled" then :"circle-slash"
        else running? ? :"loader-circle" : :check
        end
      end

      def icon_class
        case outcome_status
        when "partial" then css(:icon_warning)
        when "failed" then css(:icon_destructive)
        when "cancelled" then css(:icon_muted)
        else running? ? css(:icon_running) : css(:icon_success)
        end
      end

      def fill_class
        tone = case outcome_status
        when "success" then :fill_success
        when "partial" then :fill_warning
        when "failed" then :fill_destructive
        when "cancelled" then :fill_cancelled
        else finished? ? :fill_success : :fill_live
        end
        class_names(css(:fill), css(tone))
      end

      def mono_class = SURFACES::MONO

      def cancellable? = running? && cancel_url.present?
    end
  end
end
