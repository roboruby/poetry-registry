# frozen_string_literal: true

module Community
  module AstryxComponentMetadataList
    class Preview < Poetry::Core::Preview::Base
      FACTS = [
        [ "Name", "MetadataList" ], [ "Status", "Active" ], [ "Owner", "Joey" ],
        [ "Created", "Jan 15, 2026" ], [ "Updated", "Mar 26, 2026" ], [ "Priority", "Tier 1" ]
      ].freeze

      def default = render_component { |list| facts(list, 3) }
      def titled = render_component(title: "Deployment") { |list| facts(list, 4) }
      def collapsible = render_component(max_items: 3, label: "Component") { |list| facts(list, 6) }
      def horizontal = render_component(orientation: :horizontal) { |list| facts(list, 4) }
      def multi_column = render_component(columns: :multi, class: "w-full") { |list| facts(list, 6) }
      def label_width = render_component(label_width: 120) { |list| facts(list, 3) }

      # A heading element in the title's place.
      def heading
        render_component do |list|
          list.with_heading { list.helpers.tag.h3("Deployment") }
          facts(list, 3)
        end
      end

      private

      def facts(list, number)
        FACTS.first(number).each { |name, value| list.item(label: name) { value } }
        nil
      end
    end
  end
end
