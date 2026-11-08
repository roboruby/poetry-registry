# frozen_string_literal: true

module Community
  module MapcnChoropleth
    class Preview < Poetry::Core::Preview::Base
      VISITORS = {
        "United States" => 100, "Canada" => 70, "Brazil" => 65, "United Kingdom" => 95, "Germany" => 80,
        "France" => 55, "India" => 90, "China" => 45, "Japan" => 35, "Australia" => 25,
        "South Africa" => 20, "Egypt" => 15
      }.freeze

      def default
        render_component(values: VISITORS, stops: [ 0, 25, 50, 75, 100 ], title: "Visitors by country",
                         metric: "Visitors", class: "h-[480px]")
      end
    end
  end
end
