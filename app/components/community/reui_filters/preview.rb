# frozen_string_literal: true

module Community
  module ReuiFilters
    class Preview < Poetry::Core::Preview::Base
      FIELDS = [
        { id: "title", label: "Title", type: :text, icon: :type },
        { id: "status", label: "Status", type: :select, icon: :"circle-dot", default_operator: :is_any_of,
          options: [ { value: "active", label: "Active" }, { value: "archived", label: "Archived" } ] },
        { id: "score", label: "Score", type: :number, icon: :hash }
      ].freeze

      QUERY = Query.query([ Query.rule(id: "r1", path: [ "status" ], operator: "is_any_of", value: [ "active" ]) ])

      def default
        render_component(fields: FIELDS, value: QUERY, show_clear: true)
      end

      def advanced
        render_component(fields: FIELDS, value: QUERY, variant: :advanced, advanced_mode: :inline)
      end
    end
  end
end
