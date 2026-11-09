# frozen_string_literal: true

module Community
  module AssistantUiElementsApprovalCard
    class Preview < Poetry::Core::Preview::Base
      def request
        render_component(state: "request", title: "Run command", subtitle: "Shell", command: "bin/rails db:migrate",
                         allow_once_url: "/approvals/1", always_allow_url: "/approvals/1", deny_url: "/approvals/1")
      end

      def destructive
        render_component(state: "request", variant: :destructive, icon: "trash", title: "Delete branch",
                         subtitle: "git", description: "This removes the branch on the remote.",
                         allow_once_url: "/approvals/2", deny_url: "/approvals/2", allow_once_label: "Delete")
      end

      def running = render_component(state: "running", title: "Run command", subtitle: "Shell", command: "bin/rails db:migrate")

      def done = render_component(state: "done", title: "Run command", subtitle: "Shell", command: "bin/rails db:migrate")

      def denied = render_component(state: "denied", title: "Run command", subtitle: "Shell", command: "bin/rails db:migrate")
    end
  end
end
