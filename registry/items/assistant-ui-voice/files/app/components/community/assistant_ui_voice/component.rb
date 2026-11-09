# frozen_string_literal: true

module Community
  module AssistantUiVoice
    # A voice session's control bar: a status dot, then Connect when there is
    # no live session, "Connecting..." while one starts, and Mute (or Unmute)
    # with Disconnect while it runs. With orb: true it renders the voice orb
    # instead, its state derived from the same session. The host owns the
    # session and passes it as voice:, nil or a hash with status
    # ("starting", "running", "ended"), muted and mode ("listening",
    # "speaking"). Each control is a form posting to a url the host passes;
    # a missing url renders a plain button. The Stimulus controller flips
    # the bar's state at once on submit and puts the server's state back if
    # the request fails.
    #
    # Adapted from assistant-ui's voice (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A running session
    #   <%= assistant_ui_voice(voice: { status: "running", muted: false, mode: "listening" },
    #         mute_url: "/voice/mute", unmute_url: "/voice/unmute", disconnect_url: "/voice/disconnect") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_voice

      AGENT_RULES = [
        "voice: is nil or {status: 'starting'|'running'|'ended', muted: bool, mode: 'listening'|'speaking'}; the host owns it.",
        "Each action is a form to connect_url:, mute_url:, unmute_url: or disconnect_url:; replace the bar by its id: with a Turbo Stream to settle.",
        "orb: true renders the voice orb for the same session instead of the bar."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-voice" do
            register
          end
        end
      end

      option :voice, ActiveModel::Type::Value.new, doc: "The session: nil or {status:, muted:, mode:}."
      option :thread_running, :boolean, default: false, doc: "The thread is running or awaiting action: Connect is disabled."
      option :connect_url, :string, doc: "Where Connect posts."
      option :mute_url, :string, doc: "Where Mute posts."
      option :unmute_url, :string, doc: "Where Unmute posts."
      option :disconnect_url, :string, doc: "Where Disconnect posts."
      option :id, :string, doc: "The bar's DOM id, for a Turbo Stream to replace."
      option :orb, :boolean, default: false, doc: "Render the voice orb instead of the bar."
      option :variant, :string, default: "default", doc: "The orb palette: default, blue, violet or emerald."
      option :volume, :float, default: 0.0, doc: "The orb's audio level, 0 to 1."

      part "assistant-ui-voice", "The bar's root; data-status, data-muted, data-mode and data-state carry the session"
      part "assistant-ui-voice-dot", "The status dot"
      part "assistant-ui-voice-connect", "The Connect region"
      part "assistant-ui-voice-connecting", "The Connecting... label"
      part "assistant-ui-voice-mute", "The Mute region"
      part "assistant-ui-voice-unmute", "The Unmute region"
      part "assistant-ui-voice-disconnect", "The Disconnect region"
      part "assistant-ui-voice-orb", "The wrapper around the orb"

      # The original's deriveVoiceOrbState.
      # @param voice [Hash, nil] the session
      # @return [String] idle, connecting, listening, speaking or muted
      def self.orb_state(voice)
        return "idle" if voice.nil?
        voice = voice.to_h.transform_keys(&:to_sym)
        case voice[:status].to_s
        when "starting" then "connecting"
        when "ended" then "idle"
        else
          if voice[:muted] then "muted"
          elsif voice[:mode].to_s == "speaking" then "speaking"
          else "listening"
          end
        end
      end

      def root_attributes
        super("id" => id.presence, "data-status" => status, "data-muted" => muted.to_s,
              "data-mode" => mode, "data-state" => orb_state)
      end

      def orb_state = self.class.orb_state(voice)

      def status
        return "ended" if voice.nil?
        value = voice.to_h.transform_keys(&:to_sym)[:status].to_s
        value.presence || "ended"
      end

      def muted = voice.nil? ? false : voice.to_h.transform_keys(&:to_sym)[:muted] ? true : false

      def mode = (voice.nil? ? nil : voice.to_h.transform_keys(&:to_sym)[:mode]).to_s.presence || "listening"
    end
  end
end
