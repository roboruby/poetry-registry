# frozen_string_literal: true

module Community
  module AssistantUiElementsWebSearch
    # A search in progress or done: the query chip, a status line (a shimmer
    # while searching, then how many sources were read) and the first
    # visible_results rows, each with the domain's initial, the page title
    # and the domain.
    #
    # Adapted from @assistant-ui/elements-web-search (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_web_search(query: "rails 8", results: [{ title: "Rails 8.0", domain: "rubyonrails.org" }], visible_results: 1, searching: true) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_web_search

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "results: are hashes {title:, domain:}; only the first visible_results rows render (clamped to 0..results.size).",
        "searching: true shows the shimmering Searching label; false counts results: 'No sources found', 'Read 1 source' or 'Read N sources', " \
        "of the whole list and not of the rows shown."
      ].freeze

      option :query, :string, default: "", doc: "The search text shown in the chip."
      option :results, ActiveModel::Type::Value.new, default: [], doc: "Results {title:, domain:}, in order."
      option :visible_results, :integer, default: 0, doc: "How many results to show."
      option :searching, :boolean, default: false, doc: "True while the search runs."
      option :id, :string, default: nil, doc: "DOM id of the root, for a Turbo Stream replace."

      part "assistant-ui-elements-web-search", "The root"
      part "assistant-ui-elements-web-search-query", "The query chip"
      part "assistant-ui-elements-web-search-status", "The status line"
      part "assistant-ui-elements-web-search-results", "The results list"
      part "assistant-ui-elements-web-search-result", "One result row"
      part "assistant-ui-elements-web-search-initial", "The domain's initial"
      part "assistant-ui-elements-web-search-title", "The result title"
      part "assistant-ui-elements-web-search-domain", "The result domain"

      def rows
        RANGE.take(Array(results).map { |result| result.to_h.symbolize_keys }, visible_results)
      end

      def initial(row) = row[:domain].to_s[0].to_s.upcase

      # The finished search's line, counting every result passed.
      def status_text
        count = Array(results).size
        return "No sources found" if count.zero?

        "Read #{count} #{count == 1 ? "source" : "sources"}"
      end

      private

      def field = SURFACES::FIELD
      def mono = SURFACES::MONO
    end
  end
end
