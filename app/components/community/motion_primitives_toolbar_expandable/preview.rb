# frozen_string_literal: true

module Community
  module MotionPrimitivesToolbarExpandable
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |toolbar|
          toolbar.with_item(label: "User", icon: :user) { tag.span("Ibelick") }
          toolbar.with_item(label: "Messages", icon: :"message-circle") { "You have 3 new messages." }
          toolbar.with_item(label: "Documents", icon: :folder) { "Project_Proposal.pdf" }
        end
      end

      def opened
        render_component(active: "Messages") do |toolbar|
          toolbar.with_item(label: "User", icon: :user) { tag.span("Ibelick") }
          toolbar.with_item(label: "Messages", icon: :"message-circle") { "You have 3 new messages." }
        end
      end
    end
  end
end
