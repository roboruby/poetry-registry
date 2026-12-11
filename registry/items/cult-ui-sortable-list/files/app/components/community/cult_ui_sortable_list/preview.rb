# frozen_string_literal: true

module Community
  module CultUiSortableList
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Release steps", items: [
          { id: 1, text: "Freeze the branch" },
          { id: 2, text: "Write the changelog", checked: true },
          { id: 3, text: "Tag the release" }
        ])
      end

      def with_panel
        render_component(id: "sortable-list-preview", label: "Agent workflow", open: "2", addable: true, max_items: 4,
                         items: [ { id: 1, text: "Gather Data" }, { id: 2, text: "Analyze Copy" } ]) do |item|
          "Settings for #{item[:text].presence || "a new step"}"
        end
      end
    end
  end
end
