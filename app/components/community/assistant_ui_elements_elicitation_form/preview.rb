# frozen_string_literal: true

module Community
  module AssistantUiElementsElicitationForm
    class Preview < Poetry::Core::Preview::Base
      FIELDS = [
        { name: "repository", label: "Repository", value: "", kind: "text", required: true },
        { name: "strategy", label: "Merge strategy", value: "Squash", kind: "choice", options: %w[Rebase Merge Squash], required: true },
        { name: "run_ci", label: "Run CI on push", value: "true", kind: "toggle" }
      ].freeze

      MESSAGE = "The deploy server needs a target before it opens the release."

      def request
        render_component(server: "deploy-tools", message: MESSAGE, fields: FIELDS, url: "/elicitations/1",
                         decline_url: "/elicitations/1/decline")
      end

      def read_only = render_component(server: "deploy-tools", message: MESSAGE, fields: FIELDS)

      def accepted = render_component(server: "deploy-tools", message: MESSAGE, fields: FIELDS, state: "accepted")

      def declined = render_component(server: "deploy-tools", message: MESSAGE, fields: FIELDS, state: "declined")
    end
  end
end
