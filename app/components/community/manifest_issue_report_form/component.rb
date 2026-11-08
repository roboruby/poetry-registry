# frozen_string_literal: true

module Community
  module ManifestIssueReportForm
    # A compact issue report for IT support or an internal help desk: name
    # and email, team, location, a category whose subcategory list follows
    # it, the issue's title and description, a collapsible Impact &
    # Urgency section (impact, urgency, frequency, start date) and an
    # Additional Context section (actions already tried, office,
    # workstation, comments), file attachments and Submit. The two
    # sections open one at a time; Impact & Urgency starts open. The form
    # posts to url: as params[:issue_report].
    #
    # Adapted from Manifest UI's issue-report-form (MIT, Copyright (c) 2026
    # MNFST, Inc), https://github.com/mnfst/manifest.
    #
    # @example
    #   <%= manifest_issue_report_form(url: issues_path, title: "Report an Issue",
    #         teams: %w[Engineering Design], categories: { "Software" => %w[Email VPN] }) %>
    class Component < Poetry::Core::Component
      helper :manifest_issue_report_form

      SCOPE = :issue_report

      AGENT_RULES = [
        "categories: is a hash of category name to its list of subcategory names.",
        "impacts:, urgencies: and frequencies: are lists of { value:, label: } hashes (a plain string is both).",
        "The form posts to url: as params[:issue_report]; attempted_actions and attachments arrive as arrays."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-issue-report-form" do
            register
            action :change, on: %w[poetry:select:change turbo:morph-element]
          end
        end
      end

      option :url, :string, doc: "Where the form posts (defaults to the current page)."
      option :title, :string, doc: "The heading over the form."
      option :show_title, :boolean, default: true, doc: "Whether the title shows."
      option :teams, ActiveModel::Type::Value.new, default: [], doc: "The Team choices, a list of strings."
      option :locations, ActiveModel::Type::Value.new, default: [], doc: "The Location choices, a list of strings."
      option :categories, ActiveModel::Type::Value.new, default: {},
                                                       doc: "A hash of category name to its subcategory names."
      option :impacts, ActiveModel::Type::Value.new, default: [], doc: "The Impact choices, { value:, label: } hashes."
      option :urgencies, ActiveModel::Type::Value.new, default: [], doc: "The Urgency choices, { value:, label: } hashes."
      option :frequencies, ActiveModel::Type::Value.new, default: [],
                                                        doc: "The Frequency choices, { value:, label: } hashes."
      option :attempted_actions, ActiveModel::Type::Value.new, default: [],
                                                              doc: "Troubleshooting steps a reporter can mark as tried."

      part "manifest-issue-report-form", "The card holding the title and the form"
      part "manifest-issue-report-form-subcategory", "One category's subcategory select (the first stands in until a category is picked)"
      part "manifest-issue-report-form-action", "One attempted-action chip: a checkbox worn as a pill"
      part "manifest-issue-report-form-actions", "The row of Attach a file and Submit, the attached files above it"

      private

      def instance_id = @instance_id ||= poetry_instance_id("manifest-issue-report-form")
      def namespace = instance_id.tr("-", "_")
      def titled? = show_title && title.present?

      def category_map
        @category_map ||= (categories || {}).to_h.transform_keys(&:to_s).transform_values { |subs| Array(subs).map(&:to_s) }
      end

      def pairs(list)
        Array(list).map do |entry|
          next [ entry.to_s, entry.to_s ] unless entry.respond_to?(:to_h)

          entry = entry.to_h.with_indifferent_access
          [ (entry[:label].presence || entry[:value]).to_s, entry[:value].to_s ]
        end
      end

      def strings(list) = Array(list).map(&:to_s)

      def subcategory_id(form, index = nil)
        base = form.field_id(:subcategory)
        index ? "#{base}_#{index}" : base
      end

      def action_id(form, index) = "#{form.field_id(:attempted_actions)}_#{index}"
    end
  end
end
