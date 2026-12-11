# frozen_string_literal: true

module Community
  module AstryxComponentPowerSearch
    class Preview < Poetry::Core::Preview::Base
      STATUS = { key: "status", label: "Status", operators: [
        { key: "is", i18n_key: "is", value: { type: "enum", values: [
          { value: "open", label: "Open" }, { value: "in_progress", label: "In Progress" }, { value: "closed", label: "Closed" }
        ] } }
      ] }.freeze
      TITLE = { key: "title", label: "Title", operators: [
        { key: "contains", i18n_key: "contains", value: { type: "string" } },
        { key: "not_contains", i18n_key: "notContains", value: { type: "string" } }
      ] }.freeze
      CONFIG = { name: "Issues", fields: [ STATUS, TITLE ] }.freeze
      FILTERS = [
        { field: "status", operator: "is", value: { type: "enum", value: "open" } },
        { field: "title", operator: "contains", value: { type: "string", value: "dashboard" } }
      ].freeze
      EVERY_TYPE = { name: "Every type", content_search_field_key: "title", fields: [
        STATUS, TITLE,
        { key: "points", label: "Points", operators: [ { key: "gt", i18n_key: "greaterThan", value: { type: "integer", min_value: 0 } } ] },
        { key: "due", label: "Due", operators: [
          { key: "before", i18n_key: "before", value: { type: "date_absolute" } },
          { key: "within", label: "is within", value: { type: "date_relative" } },
          { key: "between", i18n_key: "between", value: { type: "date_range" } }
        ] },
        { key: "at", label: "Time", operators: [ { key: "after", i18n_key: "after", value: { type: "time" } } ] },
        { key: "labels", label: "Labels", operators: [ { key: "any", i18n_key: "isAnyOf", value: { type: "string_list" } } ] },
        { key: "owner", label: "Owner", operators: [
          { key: "any", i18n_key: "isAnyOf", value: { type: "entity_list", entities: [ { id: "u1", label: "Alice Johnson" } ] } }
        ] },
        { key: "starred", label: "Starred", operators: [ { key: "yes", i18n_key: "isTrue", value: { type: "empty" } } ] }
      ] }.freeze

      def default
        render_component(id: "preview-search", name: "filters", config: CONFIG, filters: FILTERS,
                         placeholder: "Search by status, title...")
      end

      def every_type
        render_component(id: "preview-every", name: "every", config: EVERY_TYPE, start_icon: :search, result_count: 12,
                         filters: [ { field: "due", operator: "between",
                                      value: { type: "date_range", value: { start: "2026-01-05", end: "2026-01-12" } } } ]) do |search|
          search.with_end_content { "Saved" }
        end
      end

      def read_only
        render_component(id: "preview-read-only", name: "locked", config: CONFIG, filters: FILTERS, read_only: true)
      end

      def disabled
        render_component(id: "preview-disabled", config: CONFIG, filters: FILTERS, disabled: true,
                         disabled_message: "You need the Editor role to filter")
      end

      def error
        render_component(id: "preview-error", config: CONFIG, size: :lg, loading: true, status: :error,
                         status_message: "Filters could not load", status_variant: :tooltip,
                         filters: [ FILTERS.first.merge(read_only: true) ])
      end
    end
  end
end
