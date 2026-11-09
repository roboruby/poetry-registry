# frozen_string_literal: true

module Community
  module AssistantUiElementsComparisonCard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          trait_labels: [ "Zero setup", "Concurrent writes" ], recommended_id: "pg",
          reason: "Postgres handles concurrent writers; SQLite is simpler to start.",
          options: [
            { id: "pg", name: "Postgres", headline: "Server database", traits: [ "Managed hosting", "Many writers" ] },
            { id: "sqlite", name: "SQLite", headline: "File database", traits: [ "Nothing to run", false ] }
          ]
        )
      end
    end
  end
end
