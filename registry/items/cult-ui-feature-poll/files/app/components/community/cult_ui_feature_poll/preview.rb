# frozen_string_literal: true

module Community
  module CultUiFeaturePoll
    class Preview < Poetry::Core::Preview::Base
      VOTES = { "speed" => 42, "dx" => 28, "docs" => 30 }.freeze

      def default
        render_component(votes: VOTES, show_results: true, progress: true, footer: true, submit: "Submit Vote",
                         label: "Features") do |poll|
          poll.with_option(value: "speed", label: "Faster builds")
          poll.with_option(value: "dx", label: "Better DX")
          poll.with_option(value: "docs", label: "Clearer docs")
        end
      end

      def voted
        render_component(votes: VOTES, voted: true, progress: true, footer: true, value: "dx", label: "Features") do |poll|
          poll.with_option(value: "speed", label: "Faster builds")
          poll.with_option(value: "dx", label: "Better DX")
          poll.with_option(value: "docs", label: "Clearer docs")
        end
      end

      def multiple_in_a_form
        render_component(multiple: true, max: 2, votes: VOTES, show_results: true, footer: true, submit: "Submit",
                         url: "/polls/1/votes", name: "features", label: "Features") do |poll|
          poll.with_option(value: "speed", label: "Faster builds", description: "Reduce compile and CI time")
          poll.with_option(value: "dx", label: "Better DX", description: "Improved tooling and workflows")
          poll.with_option(value: "docs", label: "Clearer docs", description: "More examples and guides")
        end
      end
    end
  end
end
