# frozen_string_literal: true

module Community
  module ShadcnSpaceRating03
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(name: "score", legend: "How easy are we to do business with?")
      def chosen = render_component(name: "score", legend: "How likely are you to recommend us?", value: 8, low_label: "Not likely", high_label: "Very likely")
      def disabled = render_component(name: "score", legend: "How easy are we to do business with?", value: 3, disabled: true)
    end
  end
end
