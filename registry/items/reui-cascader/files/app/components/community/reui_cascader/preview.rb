# frozen_string_literal: true

module Community
  module ReuiCascader
    class Preview < Poetry::Core::Preview::Base
      ITEMS = [
        { value: "record-id", label: "Record ID", icon: :hash },
        { value: "person", label: "Person", icon: :users, children: [
          { value: "person.name", label: "Name", icon: :type, description: "First and last" },
          { value: "person.email", label: "Email addresses", icon: :"at-sign", keywords: [ "mail" ] },
          { value: "person.company", label: "Company", icon: :users, children: [
            { value: "person.company.name", label: "Company name", icon: :type },
            { value: "person.company.domain", label: "Domain", icon: :type, disabled: true }
          ] }
        ] },
        { value: "created-at", label: "Created at", icon: :"calendar-clock" }
      ].freeze

      def default
        render_component(items: ITEMS, value: "person.company.name", placeholder: "Select an attribute",
                         trigger_label: "Attribute", name: "attribute")
      end

      def tree
        render_component(items: ITEMS, mode: :tree, multiple: true, cascade: true, selectable: :any,
                         expanded: [ "person" ], value: [ "person.name" ], trigger_label: "Attributes")
      end

      def inline
        render_component(items: ITEMS, inline: true, indicator: false, search_scope: :global, path: [ "person" ],
                         class: "w-72")
      end

      def level
        render_component(items: ITEMS.last(1), level: "", next_cursor: "1")
      end
    end
  end
end
