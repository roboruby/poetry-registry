# frozen_string_literal: true

module Community
  module AstryxComponentTableSelectionToolbar
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(table: "preview-table", selected_count: 2) do |toolbar|
          view = toolbar.helpers
          toolbar.with_start_content do
            view.safe_join([ view.poetry_button(variant: :ghost, size: :sm) { "Export" },
                             view.poetry_button(variant: :ghost, size: :sm) { "Delete" } ])
          end
          nil
        end
      end

      def other_words
        render_component(table: "preview-table", selected_count: 3, label: "Invoice actions",
                         count_label: "%{count} invoices selected", clear_label: "Clear invoices")
      end
    end
  end
end
