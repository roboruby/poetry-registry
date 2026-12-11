# frozen_string_literal: true

module Community
  module CultUiTypewriter
    # A line that types a base text once and then loops other texts: each
    # one types in, holds, deletes and gives way to the next, one every four
    # seconds, beside a blinking bar. The server renders the base text
    # followed by the first text, finished and still, for a screen reader to
    # read once; a small time-based controller runs the typing in an
    # aria-hidden copy and leaves the finished text in place under reduced
    # motion.
    #
    # Adapted from cult-ui's typewriter (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A base text and three texts that follow it
    #   <%= cult_ui_typewriter(base_text: "Yo ", texts: ["Testing 124", "Sick af"], delay: 1) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_typewriter

      # The texts the original loops when none are given.
      DEFAULT_TEXTS = [
        "quiz page with questions and answers",
        "blog Article Details Page Layout",
        "ecommerce dashboard with a sidebar",
        "ui like platform.openai.com....",
        "buttttton",
        "aop that tracks non-standard split sleep cycles",
        "transparent card to showcase achievements of a user"
      ].freeze

      AGENT_RULES = [
        "texts: is the list that loops after base_text; blank gives the original's seven texts. The server renders " \
        "base_text and the first text, finished; the controller types them from nothing when motion is on.",
        "delay: is seconds. The base text types after delay, the loop starts delay + 1 seconds after that, and each " \
        "text takes four seconds (type, hold, delete, hold)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-typewriter" do
            register
            value :base, from: :base_text
            value :texts, from: :texts_json
            value :delay
          end
        end
        on :display do
          controller(:"community--cult-ui-typewriter") { target :display }
        end
      end

      option :texts, ActiveModel::Type::Value.new, default: [], doc: "The texts that loop after the base text; blank loops the original's seven."
      option :delay, :float, default: 1, doc: "Seconds before the base text starts to type; the loop starts that many seconds plus one after it ends."
      option :base_text, :string, default: "", doc: "The text typed once, before the loop; it stays on the line."

      part "cult-ui-typewriter", "The line: an inline span"
      part "cult-ui-typewriter-reader", "The base text and the first text for screen readers, visually hidden"
      part "cult-ui-typewriter-display", "The visible text, typed by the controller; aria-hidden"
      part "cult-ui-typewriter-cursor", "The blinking bar after the text; aria-hidden"

      def before_render
        raise ArgumentError, "delay: must not be negative" if delay.negative?
      end

      def call
        element_tag(:span, **root_attributes) do
          safe_join([
            element_tag(:span, finished, **element_attributes(:reader)),
            element_tag(:span, finished, **element_attributes(:display, { "aria-hidden" => "true" })),
            element_tag(:span, "", **element_attributes(:cursor, { "aria-hidden" => "true" }))
          ])
        end
      end

      # The texts that loop, as strings.
      #
      # @return [Array<String>]
      def loop_texts
        list = Array(texts).map(&:to_s).reject(&:empty?)
        list.empty? ? DEFAULT_TEXTS : list
      end

      # What the server shows: the base text, then the first text.
      #
      # @return [String]
      def finished = "#{base_text}#{loop_texts.first}"

      private

      def texts_json = loop_texts.to_json
    end
  end
end
