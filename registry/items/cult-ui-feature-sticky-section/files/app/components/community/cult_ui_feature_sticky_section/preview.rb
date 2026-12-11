# frozen_string_literal: true

module Community
  module CultUiFeatureStickySection
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "[--cult-ui-feature-sticky-section-panel-min-height:240px]") do |sticky|
          sticky.with_section(title: "Overview") { "This is the first section." }
          sticky.with_section(title: "Details") { "This is the second section." }
          sticky.with_section(title: "Summary") { "This is the third section." }
        end
      end

      def second_active
        render_component(value: 1, class: "[--cult-ui-feature-sticky-section-panel-min-height:240px]") do |sticky|
          sticky.with_section(title: "Overview") { "This is the first section." }
          sticky.with_section(title: "Details") { "This is the second section." }
        end
      end
    end
  end
end
