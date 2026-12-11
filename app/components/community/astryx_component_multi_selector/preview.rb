# frozen_string_literal: true

module Community
  module AstryxComponentMultiSelector
    class Preview < Poetry::Core::Preview::Base
      COLUMNS = %w[Name Email Role Status Created].freeze
      COUNTRIES = [ "Australia", "Brazil", "Canada", "France", "Germany", "India", "Japan", "Mexico" ].freeze

      def default
        render_component(id: "preview-columns", name: "columns", label: "Columns", placeholder: "Select columns...",
                         options: COLUMNS)
      end

      def labels
        render_component(id: "preview-labels", name: "visible", label: "Visible columns", options: COLUMNS,
                         value: %w[Name Email], trigger_display: :labels, select_all: true, clear: true)
      end

      def badges
        render_component(id: "preview-badges", label: "Countries", options: COUNTRIES, value: %w[Canada Japan France India],
                         trigger_display: :badges, search: true, select_all: true)
      end

      def error
        render_component(id: "preview-error", label: "Columns", options: COLUMNS, status: :error,
                         status_message: "Choose at least one column")
      end

      def ghost
        render_component(id: "preview-ghost", label: "Status", label_hidden: true, variant: :ghost, trigger_display: :labels,
                         options: %w[Active Inactive Pending Archived], value: %w[Active])
      end

      def disabled
        render_component(id: "preview-locked", label: "Columns", options: COLUMNS, value: %w[Name], disabled: true,
                         disabled_message: "You need the Editor role to change this")
      end
    end
  end
end
