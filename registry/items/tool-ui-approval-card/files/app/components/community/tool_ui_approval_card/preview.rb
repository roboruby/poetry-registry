# frozen_string_literal: true

module Community
  module ToolUiApprovalCard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(title: "Deploy to production?", description: "This ships the main branch to every region.", icon: "rocket",
          metadata: [ { key: "Branch", value: "main" }, { key: "Commit", value: "a1b2c3d" } ])
      end

      def destructive
        render_component(title: "Delete the database?", icon: "trash", variant: :destructive, confirm_label: "Delete")
      end

      def approved
        render_component(title: "Deploy to production?", choice: "approved")
      end
    end
  end
end
