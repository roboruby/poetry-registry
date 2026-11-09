# frozen_string_literal: true

module Community
  module AssistantUiElementsAgentCard
    class Preview < Poetry::Core::Preview::Base
      SKILLS = [
        { name: "search", description: "Search the web and cite sources" },
        { name: "summarize", description: "Condense long documents" }
      ].freeze

      def default
        render_component(name: "Research agent", description: "Finds sources and drafts a brief.", provider: "Acme Labs",
                         version: "1.2.0", model: "gpt-5", endpoint: "https://agents.acme.dev/a2a", skills: SKILLS,
                         connected: false, connect_url: "#")
      end

      def connected
        render_component(name: "Research agent", description: "Finds sources and drafts a brief.", provider: "Acme Labs",
                         version: "1.2.0", model: "gpt-5", endpoint: "https://agents.acme.dev/a2a", skills: SKILLS, connected: true)
      end
    end
  end
end
