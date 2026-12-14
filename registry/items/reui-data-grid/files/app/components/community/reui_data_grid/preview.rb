# frozen_string_literal: true

module Community
  module ReuiDataGrid
    class Preview < Poetry::Core::Preview::Base
      PEOPLE = [
        { id: "1", name: "Alex Johnson", email: "alex@apple.com", company: "Apple", balance: 5143.03 },
        { id: "2", name: "Sarah Chen", email: "sarah@openai.com", company: "OpenAI", balance: 4321.87 },
        { id: "3", name: "Michael Rodriguez", email: "michael@meta.com", company: "Meta", balance: 7654.98 },
        { id: "4", name: "Emma Wilson", email: "emma@tesla.com", company: "Tesla", balance: 3456.45 }
      ].freeze

      TEAMS = [
        { id: "eng", name: "Engineering", children: [ { id: "eng-1", name: "Alex Johnson" }, { id: "eng-2", name: "Sarah Chen" } ] },
        { id: "design", name: "Design", children: [ { id: "design-1", name: "Emma Wilson" } ] }
      ].freeze

      def default
        render_component(rows: PEOPLE, total: 12, per_page: 4, path: ->(params) { "?#{params.to_query}" },
                         class: "space-y-2.5") do |grid|
          grid.column(:name, title: "Name", size: 180)
          grid.column(:email, title: "Email", size: 220)
          grid.column(:balance, title: "Balance", size: 120, header_class: "text-end", cell_class: "text-end") do |person|
            format("$%.2f", person[:balance])
          end
          safe_join([ grid.container { grid.scroll_area { grid.table } }, grid.pagination ])
        end
      end

      def column_menus
        state = Poetry::Ui::DataTable::State.new(sort: "name", dir: "asc", sortable: %w[name company])
        render_component(rows: PEOPLE, state: state, per_page: 10, path: ->(params) { "?#{params.to_query}" },
                         columns_pinnable: true, columns_movable: true, class: "space-y-2.5") do |grid|
          grid.column(:select, header: :select_all, size: 44, resizable: false) { grid.row_select }
          grid.column(:name, title: "Name", size: 180, sortable: true, header: :column_header)
          grid.column(:company, title: "Company", size: 140, sortable: true, header: :column_header)
          grid.column(:email, title: "Email", size: 220, header: :column_header)
          safe_join([ grid.container { grid.scroll_area { grid.table } }, grid.pagination ])
        end
      end

      def tree_rows
        render_component(rows: TEAMS, children_key: :children, expanded: %w[eng], per_page: 4,
                         path: ->(params) { "?#{params.to_query}" }, columns_resizable: true, class: "space-y-2.5") do |grid|
          grid.column(:name, title: "Name", size: 240) do |team|
            safe_join([ grid.row_expand, team[:name] ])
          end
          grid.column(:id, title: "Id", size: 160)
          safe_join([
                      grid.container do
                        grid.scroll_area do
                          grid.table do
                            grid.foot_row { safe_join([ grid.foot_cell { "Teams" }, grid.foot_cell { "2" } ]) }
                          end
                        end
                      end,
                      grid.pagination(sizes: [ 4, 8 ])
                    ])
        end
      end

      def states
        bar = embed(Poetry::Ui::Skeleton::Component.new(class: "h-4 w-24"))
        render_component(rows: [], per_page: 3, path: ->(params) { "?#{params.to_query}" }, loading: true,
                         class: "space-y-2.5") do |grid|
          grid.column(:name, title: "Name", size: 180, skeleton: bar)
          grid.column(:email, title: "Email", size: 220)
          safe_join([ grid.container { grid.scroll_area { grid.table } }, grid.pagination ])
        end
      end
    end
  end
end
