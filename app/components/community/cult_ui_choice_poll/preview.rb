# frozen_string_literal: true

module Community
  module CultUiChoicePoll
    class Preview < Poetry::Core::Preview::Base
      VOTES = { "slack" => 234, "notion" => 189, "github" => 156 }.freeze

      def default
        render_component(votes: VOTES, show_results: true, submit: "Submit Vote", label: "Integrations") do |poll|
          poll.with_option(value: "slack", label: "Slack")
          poll.with_option(value: "notion", label: "Notion")
          poll.with_option(value: "github", label: "GitHub")
        end
      end

      def voted
        render_component(votes: VOTES, show_results: true, voted: true, value: "github", label: "Integrations") do |poll|
          poll.with_option(value: "slack", label: "Slack")
          poll.with_option(value: "notion", label: "Notion")
          poll.with_option(value: "github", label: "GitHub")
        end
      end

      def multiple_in_a_form
        render_component(multiple: true, max: 2, votes: VOTES, show_results: true, submit: "Submit",
                         url: "/polls/1/votes", name: "integrations", label: "Integrations") do |poll|
          poll.with_option(value: "slack", label: "Slack", description: "Team communication")
          poll.with_option(value: "notion", label: "Notion", description: "Documentation")
          poll.with_option(value: "github", label: "GitHub", description: "Code repositories")
        end
      end
    end
  end
end
