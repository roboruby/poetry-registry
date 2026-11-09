# frozen_string_literal: true

module Community
  module AssistantUiElementsPromptLibrary
    class Preview < Poetry::Core::Preview::Base
      PROMPTS = [
        { id: "summary", name: "Summarise a thread",
          body: "Summarise the conversation in {length} bullet points for {audience}.", variables: %w[length audience] },
        { id: "review", name: "Review a pull request",
          body: "Review the diff for bugs, missing tests and unclear names. Be direct.", variables: [] },
        { id: "email", name: "Draft a reply email",
          body: "Write a reply to {sender} that answers their question about {topic} in a friendly tone.",
          variables: %w[sender topic] }
      ].freeze

      def default = render_component(prompts: PROMPTS, selected_id: "summary", insert_url: "/composer/insert")
      def filtered = render_component(prompts: PROMPTS, query: "re", selected_id: "review", insert_url: "/composer/insert")
      def empty = render_component(prompts: PROMPTS, query: "zebra")
      def static = render_component(prompts: PROMPTS, selectable: false)
    end
  end
end
