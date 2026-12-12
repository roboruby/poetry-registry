# frozen_string_literal: true

module Community
  module AstryxComponentTransferList
    class Preview < Poetry::Core::Preview::Base
      FIELDS = [
        { value: "name", label: "Name", group: "Details", transfer_disabled: true, disabled_message: "Name is always shown" },
        { value: "status", label: "Status", group: "Details" },
        { value: "owner", label: "Owner", group: "People", description: "Person responsible" },
        { value: "team", label: "Team", group: "People" },
        { value: "notes", label: "Notes" }
      ].freeze

      def default
        render_component(label: "Table columns", name: "columns", options: FIELDS, value: %w[name status])
      end

      def search_and_bulk
        render_component(label: "Table columns", description: "Choose and order the columns", options: FIELDS,
                         value: %w[name owner], search: true, select_all: true, clear: true)
      end

      def disabled
        render_component(label: "Table columns", options: FIELDS, value: %w[name], disabled: true)
      end
    end
  end
end
