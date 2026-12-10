# frozen_string_literal: true

module Community
  module AstryxComponentBanner
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(status: :info, title: "System maintenance scheduled",
                         description: "The platform will be briefly unavailable on Sunday from 2 to 4 AM PST.")
      end

      def dismissible
        render_component(status: :success, title: "Deployment complete",
                         description: "Version 3.2.0 is now live in production.", dismissible: true)
      end

      def collapsible
        render_component(status: :error, title: "Multiple errors found",
                         description: "The following issues need to be resolved.", open: true) { |banner| errors(banner.helpers) }
      end

      private

      def errors(view)
        view.tag.ul(view.safe_join([ view.tag.li("Email address is invalid"), view.tag.li("Password must be at least 8 characters") ]),
                    class: "list-disc ps-5 text-sm")
      end
    end
  end
end
