# frozen_string_literal: true

module Community
  module AstryxComponentSelectableCard
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "Pro plan", class: "w-80") { "$29/month, unlimited projects and priority support." }
      def selected = render_component(label: "Pro plan", selected: true, class: "w-80") { "$29/month, unlimited projects." }
      def elevated = render_component(label: "Weekly digest", elevation: :low, selected: true, class: "w-80") { "Weekly digest" }
      def palette = render_component(label: "React", variant: :blue, selected: true, class: "w-40") { "React" }
      def radio = render_component(label: "Yearly", type: :radio, name: "plan", value: "yearly", class: "w-80") { "Yearly" }
      def disabled = render_component(label: "Pro plan", disabled: true, selected: true, class: "w-80") { "Unavailable" }
    end
  end
end
