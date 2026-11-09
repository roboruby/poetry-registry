# frozen_string_literal: true

module Community
  module AssistantUiElementsConfidenceMarker
    class Preview < Poetry::Core::Preview::Base
      CLAIMS = [
        { id: "a", text: "Rails 8 ships Solid Queue.", confidence: "grounded", basis: "Rails 8 release notes" },
        { id: "b", text: "Your gems should upgrade cleanly.", confidence: "inferred", basis: "no known breaking changes" },
        { id: "c", text: "It will cut boot time in half.", confidence: "uncertain", basis: "no benchmark found" }
      ].freeze

      def hovered
        render_component(claims: CLAIMS, hovered_id: "b")
      end

      def idle
        render_component(claims: CLAIMS, hovered_id: "")
      end
    end
  end
end
