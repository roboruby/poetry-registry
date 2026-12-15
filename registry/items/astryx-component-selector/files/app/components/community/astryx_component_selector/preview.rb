# frozen_string_literal: true

module Community
  module AstryxComponentSelector
    class Preview < Poetry::Core::Preview::Base
      FRUITS = %w[Apple Banana Orange Mango Pineapple].freeze
      ROLES = [
        { value: "admin", label: "Admin", description: "Full access to all resources" },
        { value: "editor", label: "Editor", description: "Can edit and publish content" },
        { value: "viewer", label: "Viewer", description: "Read-only access" }
      ].freeze

      def default
        render_component(id: "preview-fruit", name: "fruit", label: "Fruit", placeholder: "Select a fruit...", options: FRUITS)
      end

      def chosen
        render_component(id: "preview-role", name: "role", label: "Role", options: ROLES, value: "editor", clear: true)
      end

      def searchable
        render_component(id: "preview-search", label: "Fruit", options: FRUITS, search: true)
      end

      def error
        render_component(id: "preview-error", label: "Role", placeholder: "Choose a role...", options: ROLES,
                         status: :error, status_message: "Please select a role")
      end

      def stacked_value
        render_component(id: "preview-visibility", label: "Visibility", value: "private", value_layout: :stacked,
                         options: [
                           { value: "private", label: "Private", icon: :lock, description: "Only members can access this space." },
                           { value: "public", label: "Public", icon: :globe, description: "Anyone at the company can join.",
                             layout: :inline, end_content: "12" }
                         ])
      end

      def filter_chip
        render_component(id: "preview-priority-filter", label: "Priority filter", label_hidden: true, placeholder: "Priority",
                         size: :sm, clear: true, value: "high",
                         options: %w[Urgent High Normal].map { { value: it.downcase, label: it, value_content: "Priority is #{it}" } })
      end

      def ghost
        render_component(id: "preview-view", label: "Calendar view", label_hidden: true, variant: :ghost,
                         options: [ { value: "day", label: "Day" }, { value: "week", label: "Week" } ], value: "week")
      end

      def disabled
        render_component(id: "preview-locked", label: "Owner", options: FRUITS, value: "Apple", disabled: true,
                         disabled_message: "You need the Editor role to change this")
      end
    end
  end
end
