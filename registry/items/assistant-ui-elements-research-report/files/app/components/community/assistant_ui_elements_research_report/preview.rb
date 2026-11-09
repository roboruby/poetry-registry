# frozen_string_literal: true

module Community
  module AssistantUiElementsResearchReport
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          title: "Heat pumps in cold climates",
          sources_read: 14,
          id: "report_preview",
          sections: [
            { id: "s1", heading: "How efficiency drops below freezing", state: "done", sources: 5, preview: "Modern units keep a COP above 2 down to about -15 C." },
            { id: "s2", heading: "Field data from Nordic installs", state: "writing", sources: 6 },
            { id: "s3", heading: "Costs against gas boilers", state: "pending", sources: 0 }
          ]
        )
      end
    end
  end
end
