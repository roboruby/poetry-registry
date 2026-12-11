# frozen_string_literal: true

module Community
  module AstryxComponentTable
    class Preview < Poetry::Core::Preview::Base
      USERS = [
        { id: "1", name: "Alice Johnson", email: "alice@example.com", role: "Engineer", age: 30 },
        { id: "2", name: "Bob Smith", email: "bob@example.com", role: "Designer", age: 25 },
        { id: "3", name: "Charlie Brown", email: "charlie@example.com", role: "PM", age: 35 }
      ].freeze

      def default = render_component(rows: USERS, id_key: :id, hover: true) { |table| columns(table) }
      def striped = render_component(rows: USERS, id_key: :id, striped: true) { |table| columns(table) }
      def grid = render_component(rows: USERS, id_key: :id, dividers: :grid, density: :compact) { |table| columns(table) }
      def truncated = render_component(rows: USERS, text_overflow: :truncate, class: "max-w-80") { |table| columns(table) }

      # Columns read from the rows' keys.
      def generated = render_component(rows: USERS)

      # No rows: the compact "No data" empty state across the columns.
      def empty = render_component(rows: []) { |table| columns(table) }

      # Sections composed in the block, with a footer.
      def composed
        render_component(label: "Invoice") do |table|
          table.helpers.safe_join([
            table.header { table.row { table.header_cell { "Item" } + table.header_cell(align: :end) { "Amount" } } },
            table.body { table.row { table.cell { "Design" } + table.cell(align: :end) { "$1,200" } } },
            table.footer { table.row { table.cell { "Total" } + table.cell(align: :end) { "$1,200" } } }
          ])
        end
      end

      private

      def columns(table)
        table.column(key: :name, header: "Name", width: table.proportional(1))
        table.column(key: :email, header: "Email", width: table.proportional(2))
        table.column(key: :role, header: "Role", width: table.proportional(1))
        table.column(key: :age, header: "Age", width: table.pixel(80))
        nil
      end
    end
  end
end
