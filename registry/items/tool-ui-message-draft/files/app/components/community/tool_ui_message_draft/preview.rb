# frozen_string_literal: true

module Community
  module ToolUiMessageDraft
    class Preview < Poetry::Core::Preview::Base
      def email
        render_component(subject: "Q3 planning sync", from: "alex@acme.com", to: [ "sam@acme.com", "jo@acme.com" ],
          body: "Hi both,\n\nCan we meet Thursday at 2pm to go over the Q3 plan?\n\nThanks,\nAlex")
      end

      def slack
        render_component(channel: :slack, target: { type: "channel", name: "engineering", member_count: 1243 },
          body: "The deploy is done and the dashboards look healthy.")
      end

      def sent
        render_component(channel: :slack, target: { type: "dm", name: "sam" }, body: "On my way.", outcome: "sent")
      end
    end
  end
end
