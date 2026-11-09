# frozen_string_literal: true

module Community
  module AssistantUiElementsVoiceConversation
    # A voice call: an orb that swells with the audio level, the mode's caption
    # and hint, the last turns of the transcript, and mute and end controls.
    # Each control posts to its url when given and is disabled when not.
    #
    # Adapted from @assistant-ui/elements-voice-conversation (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_voice_conversation(mode: "speaking", amplitude: 0.7, transcript: [{ id: "t1", role: "user", text: "Hi" }], mute_url: "/voice/mute", end_url: "/voice/end") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_voice_conversation

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper
      LEVEL_PROPERTY = "--community-assistant-ui-elements-voice-conversation-level"
      CONTROLLER = "community--assistant-ui-elements-voice-conversation"

      CAPTION = { "connecting" => "Connecting", "listening" => "Listening", "thinking" => "Thinking", "speaking" => "Speaking" }.freeze
      HINT = { "connecting" => "Opening the mic", "listening" => "Listening for you", "thinking" => "Working on it", "speaking" => "Playing the reply" }.freeze

      AGENT_RULES = [
        "mode is connecting, listening, thinking or speaking; transcript: is [{id:, role: \"user\" | \"assistant\", text:}].",
        "Each control is a POST form to its url (mute_url: sends muted=true|false, the new value) and a disabled button without one.",
        "The orb scales with the CSS property #{LEVEL_PROPERTY} (0 to 1) on the root; a host's audio meter may write it live."
      ].freeze

      option :mode, :string, default: "connecting", doc: "connecting, listening, thinking or speaking."
      option :amplitude, :float, default: 0.0, doc: "Audio level, clamped to 0..1."
      option :transcript, ActiveModel::Type::Value.new, default: [], doc: "Turns {id:, role:, text:}."
      option :muted, :boolean, default: false, doc: "Whether the microphone is off."
      option :mute_url, :string, default: nil, doc: "POST target for the mute toggle (field muted); absent disables it."
      option :interrupt_url, :string, default: nil, doc: "POST target for interrupting the assistant while it speaks."
      option :end_url, :string, default: nil, doc: "POST target for ending the call; absent disables it."
      option :id, :string, default: nil, doc: "DOM id of the root."

      part "assistant-ui-elements-voice-conversation", "The call card"
      part "assistant-ui-elements-voice-conversation-orb", "The orb button"
      part "assistant-ui-elements-voice-conversation-halo", "The outer halo"
      part "assistant-ui-elements-voice-conversation-ring", "The middle ring"
      part "assistant-ui-elements-voice-conversation-core", "The core"
      part "assistant-ui-elements-voice-conversation-caption", "The mode caption"
      part "assistant-ui-elements-voice-conversation-hint", "The mode hint"
      part "assistant-ui-elements-voice-conversation-hint-muted", "The mic off hint"
      part "assistant-ui-elements-voice-conversation-transcript", "The transcript"
      part "assistant-ui-elements-voice-conversation-turn", "One turn"
      part "assistant-ui-elements-voice-conversation-mute", "The mute button"
      part "assistant-ui-elements-voice-conversation-end", "The end button"

      def level = RANGE.clamp(amplitude.to_f, 0, 1)
      def mode_name = CAPTION.key?(mode.to_s) ? mode.to_s : "connecting"
      def active? = %w[listening speaking].include?(mode_name)
      def speaking? = mode_name == "speaking"
      def can_interrupt? = speaking? && interrupt_url.present?
      def caption = CAPTION[mode_name]
      def hint = can_interrupt? ? "Tap to interrupt" : HINT[mode_name]
      def level_text = level.round(3).to_s

      def turns
        Array(transcript).map { |turn| turn.to_h.symbolize_keys }
      end

      def root_attributes
        super(
          id: id.presence,
          data: {
            mode: mode_name,
            active: active?.to_s,
            muted: muted.to_s,
            controller: CONTROLLER,
            action: "turbo:morph-element->#{CONTROLLER}#reread"
          },
          style: "#{LEVEL_PROPERTY}: #{level_text}"
        )
      end

      def halo_class = class_names(css(:halo), speaking? ? "bg-chart-2/12" : "bg-foreground/[0.05]")
      def ring_class = class_names(css(:ring), speaking? ? "bg-chart-2/20" : "bg-foreground/[0.08]")

      def core_class
        tone = case mode_name
        when "connecting" then "bg-foreground/20 animate-pulse motion-reduce:animate-none"
        when "listening" then "bg-foreground/80"
        when "thinking" then "bg-foreground/30 animate-pulse motion-reduce:animate-none"
        else "bg-chart-2"
        end
        class_names(css(:core), tone)
      end

      def turn_user?(turn) = turn[:role].to_s == "user"

      def paper = SURFACES::PAPER
      def mono = SURFACES::MONO
      def ghost = SURFACES::GHOST_BUTTON
    end
  end
end
