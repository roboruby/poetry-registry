# frozen_string_literal: true

module Community
  module AssistantUiVoiceConversation
    # The live call screen bound to a thread's voice session. The host owns
    # the session and the thread and passes them in; this derives the mode,
    # picks the voice turns since the session began and renders the elements
    # voice conversation card with the last two. The wrapper always renders
    # (empty while there is no live session) so a Turbo Stream always has a
    # target to replace by id.
    #
    # Adapted from @assistant-ui/voice-conversation (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_voice_conversation(voice: { status: "running", muted: false, mode: "listening" }, messages: thread.messages, session_start: 3, amplitude: 0.4, mute_url: "/voice/mute", end_url: "/voice/end", id: "voice_conversation") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_voice_conversation

      AGENT_RULES = [
        "voice: is nil or {status: \"starting\" | \"running\" | \"ended\", muted:, mode:}; the card shows only while starting or running.",
        "messages: is the thread; only turns with metadata modality \"voice\" at or after session_start: are shown, the last two.",
        "mute_url: posts muted=true|false (the new value); end_url: posts to end the call."
      ].freeze

      option :voice, ActiveModel::Type::Value.new, default: nil, doc: "The voice session {status:, muted:, mode:}, or nil."
      option :messages, ActiveModel::Type::Value.new, default: [], doc: "The thread's messages {id:, role:, parts:, metadata:}."
      option :session_start, :integer, default: 0, doc: "Index in messages where the current session began."
      option :amplitude, :float, default: 0.0, doc: "Audio level, 0 to 1."
      option :mute_url, :string, default: nil, doc: "POST target for the mute toggle."
      option :end_url, :string, default: nil, doc: "POST target for ending the call."
      option :id, :string, default: nil, doc: "DOM id of the always-rendered wrapper."

      part "assistant-ui-voice-conversation", "The always-rendered wrapper"

      # The voice mode the card shows (the original's deriveVoiceMode).
      #
      # @param voice [Hash, nil] the session {status:, muted:, mode:}
      # @return [String, nil] nil with no session or an ended one, "connecting" while starting, else the session's mode
      def self.voice_mode(voice)
        return nil if voice.nil?
        session = voice.to_h.transform_keys(&:to_sym)
        status = session[:status].to_s
        return nil if status == "ended"
        return "connecting" if status == "starting"
        session[:mode]&.to_s
      end

      # The voice turns since the session began (the original's useVoiceTranscript).
      #
      # @param messages [Array<Hash>] the thread
      # @param start [Integer] index where the session began
      # @return [Array<Hash>] turns {id:, role: "user" | "assistant", text:}
      def self.voice_transcript(messages, start: 0)
        Array(messages).drop(start.to_i).filter_map do |message|
          message = message.to_h.transform_keys(&:to_sym)
          metadata = (message[:metadata] || {}).to_h.transform_keys(&:to_sym)
          next unless metadata[:modality].to_s == "voice"
          text = Array(message[:parts]).filter_map do |part|
            part = part.to_h.transform_keys(&:to_sym)
            part[:text].to_s if part[:type].to_s == "text"
          end.join
          { id: message[:id], role: message[:role].to_s == "user" ? "user" : "assistant", text: text }
        end
      end

      def mode = @mode ||= self.class.voice_mode(voice)
      def mode_name = mode || "none"
      def session = voice.nil? ? {} : voice.to_h.transform_keys(&:to_sym)
      def status_name = voice.nil? ? "none" : session[:status].to_s
      def muted? = session[:muted] == true || session[:muted].to_s == "true"
      def turns = self.class.voice_transcript(messages, start: session_start).last(2)
      def wrapper_class = "contents"
    end
  end
end
