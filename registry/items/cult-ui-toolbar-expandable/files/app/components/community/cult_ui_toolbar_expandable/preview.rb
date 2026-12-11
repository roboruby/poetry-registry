# frozen_string_literal: true

module Community
  module CultUiToolbarExpandable
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(badge: "DOWNLOAD") do |toolbar|
          toolbar.with_step(value: "format", title: "Choose Format",
                            description: "Select the download format that best suits your needs.") { "ZIP Archive" }
          toolbar.with_step(value: "options", title: "Download Options",
                            description: "Configure additional options for your download.") { "Include dependencies" }
        end
      end

      def opened
        render_component(active: "options", label: "Download steps") do |toolbar|
          toolbar.with_step(value: "format", title: "Choose Format") { "ZIP Archive" }
          toolbar.with_step(value: "options", title: "Download Options") { "Include dependencies" }
        end
      end
    end
  end
end
