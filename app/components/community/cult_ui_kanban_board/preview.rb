# frozen_string_literal: true

module Community
  module CultUiKanbanBoard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(columns: [
          { id: "todo", title: "Backlog", status: "todo", cards: [
            { id: "1", title: "Draft Q2 nurture email series", tags: [ { label: "Campaign", variant: "feature" } ],
              assignee: { name: "Anika Patel" }, date: "Jan 8" },
            { id: "2", title: "Fix broken UTMs on paid search ads", tags: [ { label: "Tracking", variant: "bug" } ],
              date: "Jan 5" }
          ] },
          { id: "in-progress", title: "In flight", status: "in-progress", cards: [
            { id: "3", title: "Homepage hero & social proof block", tags: [ { label: "Creative", variant: "design" } ],
              assignee: { name: "Liam Chen" } }
          ] },
          { id: "done", title: "Launched", status: "done", cards: [
            { id: "4", title: "Spring launch landing page live", tags: [ { label: "Launch", variant: "done" } ],
              assignee: { name: "Théo Balick" }, date: "Jan 3" }
          ] }
        ])
      end

      def empty_column
        render_component(label: "Release board", columns: [
          { id: "todo", title: "Backlog", cards: [ { id: "a", title: "Write the changelog" } ] },
          { id: "done", title: "Shipped", cards: [] }
        ])
      end
    end
  end
end
