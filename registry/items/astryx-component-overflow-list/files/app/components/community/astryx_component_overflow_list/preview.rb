# frozen_string_literal: true

module Community
  module AstryxComponentOverflowList
    class Preview < Poetry::Core::Preview::Base
      ACTIONS = %w[Save Edit Duplicate Share Archive Delete].freeze

      def default = render_component(class: "max-w-80") { |list| actions(list, "+%{count} more") }
      def capped = render_component(max_visible_items: 3) { |list| actions(list, "+%{count}") }
      def collapse_from_start = render_component(collapse_from: :start, class: "max-w-72") { |list| actions(list, "+%{count} more") }
      def multi_row = render_component(gap: 1, max_rows: 2, class: "max-w-64") { |list| actions(list, "+%{count}") }

      private

      def actions(list, template)
        view = list.helpers
        ACTIONS.each { |action| list.item { view.poetry_button(variant: :secondary, size: :sm) { action } } }
        list.with_overflow { view.poetry_button(variant: :ghost, size: :sm) { list.overflow_count(template) } }
        nil
      end
    end
  end
end
