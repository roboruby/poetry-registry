# frozen_string_literal: true

module Community
  module CultUiPollWidget
    class Preview < Poetry::Core::Preview::Base
      VOTES = { "speed" => 41, "dx" => 28, "docs" => 30 }.freeze
      CHOICES = [ %w[speed Faster\ builds], %w[dx Better\ DX], %w[docs Clearer\ docs] ].freeze

      def default
        render_component(question: "Which feature matters most?", votes: VOTES,
                         description: "Pick one, then submit to see results and success state.") do |poll|
          CHOICES.each { |value, label| poll.with_option(value: value, label: label) }
        end
      end

      def popover
        render_component(mode: :popover, question: "Vote from a popover", trigger_label: "Open poll", votes: VOTES,
                         description: "Opens in a popover when you click the trigger.") do |poll|
          CHOICES.each { |value, label| poll.with_option(value: value, label: label) }
        end
      end

      def dialog
        render_component(mode: :dialog, question: "Vote in a dialog", trigger_label: "Open poll", votes: VOTES,
                         description: "Opens in a modal dialog when you click the trigger.") do |poll|
          CHOICES.each { |value, label| poll.with_option(value: value, label: label) }
        end
      end

      def voted
        render_component(question: "Which feature matters most?", votes: { "speed" => 42, "dx" => 28, "docs" => 30 },
                         voted: true, value: "speed") do |poll|
          CHOICES.each { |value, label| poll.with_option(value: value, label: label) }
        end
      end

      def multiple_in_a_form
        render_component(question: "Which features matter?", multiple: true, votes: VOTES, url: "/polls/1/votes",
                         name: "features", value: %w[speed docs]) do |poll|
          poll.with_option(value: "speed", label: "Faster builds", description: "Shorter feedback loops")
          poll.with_option(value: "dx", label: "Better DX", disabled: true)
          poll.with_option(value: "docs", label: "Clearer docs") { poll.helpers.poetry_icon(name: :"book-open") }
        end
      end
    end
  end
end
