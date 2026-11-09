# frozen_string_literal: true

module Community
  module AssistantUiElementsSpeakerIdentity
    # A transcript where each turn has a tinted avatar for its speaker kind
    # (a person, a bot, a round bot for a subagent, a wrench for a tool), the
    # speaker's name with an optional mono detail, and the text.
    #
    # Adapted from @assistant-ui/elements-speaker-identity (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_speaker_identity(turns: [{ id: "t1", kind: "user", name: "Maya", text: "Hi" }]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_speaker_identity

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "turns: are hashes {id:, kind:, name:, detail:, text:}; kind is the string user, agent, subagent or tool; detail is optional.",
        "Each row's DOM id is turn_<id>."
      ].freeze

      ICONS = { "user" => :user, "tool" => :wrench, "agent" => :bot, "subagent" => :bot }.freeze

      option :turns, ActiveModel::Type::Value.new, default: [], doc: "Turns {id:, kind:, name:, detail:, text:}, in order."

      part "assistant-ui-elements-speaker-identity", "The transcript root"
      part "assistant-ui-elements-speaker-identity-turn", "A turn row",
           states: { "data-kind" => { condition: "the speaker's kind", values: %w[user agent subagent tool] } }
      part "assistant-ui-elements-speaker-identity-avatar", "The speaker's avatar"
      part "assistant-ui-elements-speaker-identity-name", "The speaker's name"
      part "assistant-ui-elements-speaker-identity-detail", "The speaker's detail"
      part "assistant-ui-elements-speaker-identity-text", "The turn's text"

      def rows
        Array(turns).map do |turn|
          t = turn.to_h.symbolize_keys
          kind = t[:kind].to_s
          kind = "agent" unless ICONS.key?(kind)
          t.merge(kind: kind, icon: ICONS[kind])
        end
      end

      private

      def mono_class = SURFACES::MONO
    end
  end
end
