# frozen_string_literal: true

module Community
  module AssistantUiElementsComposer
    class Preview < Poetry::Core::Preview::Base
      COMMANDS = [
        { name: "summarize", description: "Condense the thread", icon: "list" },
        { name: "translate", description: "Into another language", icon: "languages" },
        { name: "explain", description: "Walk through the reasoning", icon: "lightbulb" }
      ].freeze
      MODELS = [ { name: "Opus", meta: "200k" }, { name: "Sonnet", meta: "1M" } ].freeze

      def default
        render_component(url: "/messages", commands: COMMANDS, models: MODELS, attach_url: "/attachments",
                         people: [ { name: "Ada", role: "agent" }, { name: "Grace", role: "human" } ],
                         usage: { system: 4, tools: 12, messages: 38, total: 200 })
      end

      def streaming
        render_component(url: "/messages", value: "Draft the release notes", streaming: true, stop_url: "/runs/1/stop", models: MODELS)
      end

      def recording
        render_component(url: "/messages", voice: "recording", seconds: 7, models: MODELS)
      end
    end
  end
end
