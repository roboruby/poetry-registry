# frozen_string_literal: true

module Community
  module KiboUiKanban
    class Preview < Poetry::Core::Preview::Base
      COLUMNS = [ { id: "planned", name: "Planned" }, { id: "in-progress", name: "In Progress" },
                  { id: "done", name: "Done" } ].freeze
      DATA = [
        { id: "1", name: "Write the release notes", column: "planned" },
        { id: "2", name: "Review the migration", column: "planned" },
        { id: "3", name: "Ship the importer", column: "in-progress" },
        { id: "4", name: "Fix the login redirect", column: "done" }
      ].freeze

      def default
        render_component(columns: COLUMNS, data: DATA, class: "h-80")
      end

      def with_blocks
        render_component(columns: COLUMNS, data: DATA, class: "h-80") do |kanban|
          kanban.with_header { |column| "#{column[:name]} (#{DATA.count { _1[:column] == column[:id] }})" }
          kanban.with_card { |item| "##{item[:id]} #{item[:name]}" }
        end
      end

      def empty_column
        render_component(label: "Release board", columns: COLUMNS.first(2), data: DATA.first(2), class: "h-64")
      end
    end
  end
end
