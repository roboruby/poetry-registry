# frozen_string_literal: true

module Community
  module AssistantUiElementsReadAloud
    # A paragraph read aloud: the spoken words dimmed, the current word
    # highlighted, then a play/pause button, a progress bar, the elapsed and
    # total time and a playback-speed button. The host owns speech and timing
    # and re-renders the card (by its id) as speech advances. With toggle_url:
    # the play/pause button is a POST form sending playing=true|false; with
    # rate_url: the speed button is a POST form (the server picks the next
    # rate). The controller flips the play/pause state at once on submit.
    #
    # Adapted from @assistant-ui/elements-read-aloud (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_read_aloud(words: text.split, spoken_index: 7, playing: true, rate: 1.25, elapsed: "0:04", duration: "0:11", toggle_url: toggle_path, rate_url: rate_path, id: "read_aloud_m1") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_read_aloud

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "words: is an array of strings; spoken_index: is the current word (words before it are spoken, past the end means all spoken).",
        "toggle_url:/rate_url: absent render the same buttons with no form. Re-render the card by id: as speech advances."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-read-aloud" do
            register
          end
        end
      end

      option :words, ActiveModel::Type::Value.new, default: [], doc: "The words, in order."
      option :spoken_index, :integer, default: 0, doc: "The current word's position; earlier words are spoken."
      option :playing, :boolean, default: false, doc: "Whether speech is playing."
      option :rate, ActiveModel::Type::Value.new, default: 1, doc: "Playback speed, shown as e.g. 1.25×."
      option :elapsed, :string, default: "0:00", doc: "Elapsed time label."
      option :duration, :string, default: "0:00", doc: "Total time label."
      option :toggle_url, :string, default: nil, doc: "POST target for play/pause (playing=true|false); absent renders a plain button."
      option :rate_url, :string, default: nil, doc: "POST target for the speed button; absent renders a plain button."
      option :id, :string, default: nil, doc: "DOM id the host re-renders the card by."

      part "assistant-ui-elements-read-aloud", "The root, data-playing true or false"
      part "assistant-ui-elements-read-aloud-words", "The paragraph"
      part "assistant-ui-elements-read-aloud-word", "One word, data-state spoken, current or upcoming"
      part "assistant-ui-elements-read-aloud-controls", "The controls row"
      part "assistant-ui-elements-read-aloud-toggle", "The play/pause button"
      part "assistant-ui-elements-read-aloud-play-icon", "The play icon"
      part "assistant-ui-elements-read-aloud-pause-icon", "The pause icon"
      part "assistant-ui-elements-read-aloud-progress", "The progress bar"
      part "assistant-ui-elements-read-aloud-progress-fill", "The progress fill"
      part "assistant-ui-elements-read-aloud-time", "The elapsed / total label"
      part "assistant-ui-elements-read-aloud-rate", "The speed button"
      part "assistant-ui-elements-read-aloud-volume", "The volume icon"

      def word_list = Array(words).map(&:to_s)
      def progress = RANGE.pct(spoken_index, word_list.length)
      def announced = RANGE.announced(progress)

      # JavaScript number formatting: 1, not 1.0.
      def rate_label
        value = rate.is_a?(Numeric) && rate == rate.to_i ? rate.to_i : rate
        "#{value}×"
      end

      def rate_text = rate_label.delete_suffix("×")

      def word_state(index)
        if index < spoken_index then "spoken"
        elsif index == spoken_index then "current"
        else "upcoming"
        end
      end

      def toggle_label = playing ? "Pause" : "Play"

      private

      def paper = SURFACES::PAPER
      def field = SURFACES::FIELD
      def mono = SURFACES::MONO
      def ghost = SURFACES::GHOST_BUTTON
    end
  end
end
