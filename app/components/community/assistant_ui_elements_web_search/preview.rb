# frozen_string_literal: true

module Community
  module AssistantUiElementsWebSearch
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          query: "solid queue recurring jobs rails 8",
          results: [ { title: "Recurring tasks in Solid Queue", domain: "github.com" }, { title: "Rails 8.0 release notes", domain: "rubyonrails.org" } ],
          visible_results: 2,
          searching: false
        )
      end
    end
  end
end
