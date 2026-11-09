# frozen_string_literal: true

module Community
  module AssistantUiElementsResearchReport
    # A card of report sections, each pending, writing (spinner) or done
    # (check), with a source count and an optional preview, under a
    # "done/total sections" summary.
    #
    # Adapted from @assistant-ui/elements-research-report (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_research_report(title: "Heat pumps", sources_read: 14, id: "report_1", sections: [{ id: "s1", heading: "Efficiency", state: "done", sources: 5 }]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_research_report

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "sections: are hashes {id:, heading:, state: pending|writing|done, sources:, preview:}.",
        "With id:, each section's DOM id is <id>_section_<section id>; the host replaces it to stream a state change."
      ].freeze

      option :title, :string, default: "", doc: "The report title."
      option :sections, ActiveModel::Type::Value.new, default: [], doc: "Sections {id:, heading:, state:, sources:, preview:}."
      option :sources_read, :integer, default: 0, doc: "Sources read so far."
      option :id, :string, default: nil, doc: "DOM id of the root."

      part "assistant-ui-elements-research-report", "The report root"
      part "assistant-ui-elements-research-report-header", "Title and summary"
      part "assistant-ui-elements-research-report-title", "The title"
      part "assistant-ui-elements-research-report-summary", "The done/total summary"
      part "assistant-ui-elements-research-report-sections", "The section list"
      part "assistant-ui-elements-research-report-section", "One section"
      part "assistant-ui-elements-research-report-marker", "A section's state marker"
      part "assistant-ui-elements-research-report-heading", "A section's heading"
      part "assistant-ui-elements-research-report-sources", "A section's source count"
      part "assistant-ui-elements-research-report-preview", "A section's preview"

      def items
        Array(sections).map { |section| section.to_h.symbolize_keys }
      end

      def done_count = items.count { |section| section[:state].to_s == "done" }

      def summary = "#{done_count}/#{items.size} sections · #{sources_read} sources read"

      def section_id(section) = id.present? ? "#{id}_section_#{section[:id]}" : nil

      def heading_class(section)
        class_names(css(:heading), section[:state].to_s == "pending" ? "text-muted-foreground" : "text-foreground/85")
      end

      private

      def mono = SURFACES::MONO
      def live = SURFACES::LIVE
    end
  end
end
