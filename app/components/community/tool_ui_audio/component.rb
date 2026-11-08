# frozen_string_literal: true

module Community
  module ToolUiAudio
    # An audio track in a bordered card: the artwork, the title and
    # description, and a round play button. The full variant puts the
    # artwork on top with a seek slider and both times below; the compact
    # variant is one row with a thumbnail over a blurred copy of the
    # artwork and a thin progress bar. The page renders the paused state
    # at 0:00; the controller plays, pauses, seeks and keeps the times.
    #
    # Adapted from tool-ui's audio (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A track an assistant found
    #   <%= tool_ui_audio(src: track.url, artwork: track.cover_url, title: track.title,
    #                     description: track.artist, duration_ms: track.duration_ms) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_audio

      VARIANTS = %i[full compact].freeze

      AGENT_RULES = [
        "src: is the audio file; artwork: an image URL shown beside or above it.",
        "duration_ms: lets the page show the length before the file's metadata loads."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-audio" do
            register
            value :play_label, from: :play_label
            value :pause_label, from: :pause_label
            action :seek, on: "poetry:slider:change"
          end
        end
        on :audio do
          controller :"community--tool-ui-audio" do
            target :audio
            action :played, on: :play
            action :paused, on: :pause
            action :tick, on: :timeupdate
            action :measured, on: :loadedmetadata
            action :measured, on: :durationchange
          end
        end
        on :toggle do
          controller :"community--tool-ui-audio" do
            target :toggle
            action :toggle, on: :click
          end
        end
        on :current do
          controller(:"community--tool-ui-audio") { target :current }
        end
        on :total do
          controller(:"community--tool-ui-audio") { target :total }
        end
        on :progress do
          controller(:"community--tool-ui-audio") { target :progress }
        end
        on :bar do
          controller(:"community--tool-ui-audio") { target :bar }
        end
      end

      option :src, :string, required: true, doc: "The audio file."
      option :title, :string, doc: "The track's title."
      option :description, :string, doc: "A line under the title, such as the artist."
      option :artwork, :string, doc: "An image URL: the cover above the full player, the thumbnail and backdrop of the compact one."
      option :duration_ms, :integer, doc: "The length in milliseconds, shown until the file's own metadata loads."
      style :variant, default: :full, variants: VARIANTS,
                      doc: "full: artwork on top with a seek slider; compact: one row with a progress bar."

      part "tool-ui-audio", "The article root; data-playing while the track plays"
      part "tool-ui-audio-card", "The bordered card"
      part "tool-ui-audio-artwork", "The artwork"
      part "tool-ui-audio-seek", "The seek slider (full) or the progress bar (compact)"
      part "tool-ui-audio-toggle", "The round play and pause button"

      private

      def compact? = variant == :compact

      def duration_seconds = duration_ms ? duration_ms / 1000.0 : 0

      # m:ss, the original's format.
      def clock(seconds)
        seconds = seconds.to_i
        format("%d:%02d", seconds / 60, seconds % 60)
      end

      def play_label = t("community.tool_ui_audio.play", default: "Play")

      def pause_label = t("community.tool_ui_audio.pause", default: "Pause")

      def toggle_button
        render(Poetry::Ui::Button::Component.new(size: :icon, key: :toggle, class: css(compact? ? :toggle_compact : :toggle_full),
                                                 label: play_label,
                                                 data: { slot: "tool-ui-audio-toggle" }, **stimulus_attributes_for(:toggle))) do
          safe_join([
            render(Poetry::Ui::Icon::Component.new(name: :play, class: css(:play_icon))),
            render(Poetry::Ui::Icon::Component.new(name: :pause, class: css(:pause_icon)))
          ])
        end
      end
    end
  end
end
