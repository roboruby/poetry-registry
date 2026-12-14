# frozen_string_literal: true

module Community
  module KiboUiList
    class Preview < Poetry::Core::Preview::Base
      GROUPS = [ { id: "planned", name: "Planned" }, { id: "in-progress", name: "In Progress" },
                 { id: "done", name: "Done" } ].freeze
      DATA = [
        { id: "1", name: "Write the release notes", group: "planned" },
        { id: "2", name: "Review the migration", group: "planned" },
        { id: "3", name: "Ship the importer", group: "in-progress" },
        { id: "4", name: "Fix the login redirect", group: "done" }
      ].freeze

      def default
        render_component(groups: GROUPS, data: DATA)
      end

      def with_blocks
        render_component(groups: GROUPS, data: DATA) do |list|
          list.with_header { |group| "#{group[:name]} (#{DATA.count { _1[:group] == group[:id] }})" }
          list.with_item { |item| "##{item[:id]} #{item[:name]}" }
        end
      end

      def empty_group
        render_component(label: "Release list", groups: GROUPS.first(2), data: DATA.first(2))
      end
    end
  end
end
