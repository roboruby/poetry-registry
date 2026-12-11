# frozen_string_literal: true

module Community
  module AstryxComponentCollapsibleGroup
    class Preview < Poetry::Core::Preview::Base
      def single = render_component(type: :single, value: "shipping", dividers: true) { |group| rows(group) }
      def multiple = render_component(type: :multiple, value: %w[shipping returns], dividers: true) { |group| rows(group) }
      def compact = render_component(value: "shipping", dividers: true, density: :compact) { |group| rows(group) }

      private

      def rows(group)
        group.helpers.safe_join([
          group.collapsible(value: "shipping", label: "Shipping", label_size: :body) { "Delivery takes 3 to 5 business days." },
          group.collapsible(value: "returns", label: "Returns", label_size: :body) { "Return anything within 30 days." },
          group.collapsible(value: "payment", label: "Payment", label_size: :body) { "Cards and bank transfers." }
        ])
      end
    end
  end
end
