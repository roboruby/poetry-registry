# frozen_string_literal: true

module Community
  module ManifestQuickReply
    # Predefined chat responses as pill-shaped buttons, each with an optional
    # lucide icon. A click dispatches community--manifest-quick-reply:select
    # with { reply } ({ index, label }) for the page to act on.
    #
    # Adapted from manifest-ui's quick-reply (MIT, Copyright (c) 2026 MNFST,
    # Inc), https://github.com/mnfst/manifest-ui.
    #
    # @example Offer three replies
    #   <%= manifest_quick_reply(replies: [{ label: "Yes, confirm" }, { label: "No thanks" }]) %>
    class Component < Poetry::Core::Component
      helper :manifest_quick_reply

      DEMO = [
        { label: "Yes, please" },
        { label: "No, thanks" },
        { label: "Tell me more" }
      ].freeze

      AGENT_RULES = [
        "replies: is a list of { label:, icon: } hashes; icon: is a lucide name. With no replies: the demo replies show.",
        "A click only dispatches community--manifest-quick-reply:select with { reply }; the host page posts the choice."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-quick-reply" do
            register
          end
        end
        on :reply do
          controller :"community--manifest-quick-reply" do
            action :select, on: :click
          end
        end
      end

      option :replies, ActiveModel::Type::Value.new, doc: "The replies as a list of { label:, icon: } hashes."

      part "manifest-quick-reply", "The card holding the reply pills"
      part "manifest-quick-reply-reply", "One reply pill"

      private

      def rows
        @rows ||= Array(replies.nil? ? DEMO : replies).map { _1.to_h.with_indifferent_access }
      end
    end
  end
end
