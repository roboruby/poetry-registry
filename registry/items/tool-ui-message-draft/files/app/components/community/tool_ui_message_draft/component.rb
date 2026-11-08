# frozen_string_literal: true

module Community
  module ToolUiMessageDraft
    # A message an assistant drafted, shown for review before it goes out:
    # an email (subject, From, To, Cc, Bcc) or a Slack message (channel or
    # direct message), its body clamped with Read more past 280px, and
    # Cancel and Send. Send starts an undo countdown; when it runs out the
    # draft shows "Sent at ..." and dispatches community--tool-ui-message-draft:send
    # for the page to deliver. Undo, Cancel and Escape dispatch :undo and
    # :cancel; Cancel removes the draft. outcome: renders the sent receipt
    # (or nothing, for cancelled) from the server.
    #
    # Adapted from tool-ui's message-draft (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example An email draft
    #   <%= tool_ui_message_draft(subject: "Q3 numbers", to: ["sam@acme.com"], body: draft.body) %>
    # @example A Slack draft
    #   <%= tool_ui_message_draft(channel: :slack, target: { type: "channel", name: "eng", member_count: 42 }, body: "Deploy is done") %>
    class Component < Poetry::Core::Component
      helper :tool_ui_message_draft

      CHANNELS = %i[email slack].freeze
      OUTCOMES = %w[sent cancelled].freeze
      COLLAPSED_HEIGHT = 280
      MAX_VISIBLE = 3

      AGENT_RULES = [
        "Send only dispatches community--tool-ui-message-draft:send once the undo countdown ends; the host page delivers the message.",
        "channel: :email needs subject: and to:; channel: :slack needs target: { type: \"channel\" or \"dm\", name:, member_count: }."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-message-draft" do
            register
            action :escape, on: "keydown.esc"
          end
        end
        on(:body) { controller(:"community--tool-ui-message-draft") { target :body } }
        on(:fade) { controller(:"community--tool-ui-message-draft") { target :fade } }
        on :expand do
          controller :"community--tool-ui-message-draft" do
            target :expand
            action :toggle, on: :click
          end
        end
        on(:more) { controller(:"community--tool-ui-message-draft") { target :more } }
        on(:less) { controller(:"community--tool-ui-message-draft") { target :less } }
        on(:chevron) { controller(:"community--tool-ui-message-draft") { target :chevron } }
        on(:review) { controller(:"community--tool-ui-message-draft") { target :review } }
        on(:sending) { controller(:"community--tool-ui-message-draft") { target :sending } }
        on(:countdown) { controller(:"community--tool-ui-message-draft") { target :countdown } }
        on(:sent) { controller(:"community--tool-ui-message-draft") { target :sent } }
        on(:sent_time) { controller(:"community--tool-ui-message-draft") { target :time } }
        on(:cancel) { controller(:"community--tool-ui-message-draft") { action :cancel, on: :click } }
        on(:send_button) { controller(:"community--tool-ui-message-draft") { action :start, on: :click } }
        on :undo do
          controller :"community--tool-ui-message-draft" do
            target :undo
            action :undo, on: :click
          end
        end
      end

      option :body, :string, required: true, doc: "The message text; line breaks are kept."
      option :channel, :symbol, default: :email, doc: "email or slack."
      option :subject, :string, doc: "The email's subject, its title."
      option :from, :string, doc: "The email's sender."
      option :to, ActiveModel::Type::Value.new, default: [], doc: "The email's recipients, a list of strings; three show, then +n more."
      option :cc, ActiveModel::Type::Value.new, default: [], doc: "Cc recipients, a list of strings."
      option :bcc, ActiveModel::Type::Value.new, default: [], doc: "Bcc recipients, a list of strings, shown muted."
      option :target, ActiveModel::Type::Value.new, default: {}, doc: "The Slack destination: { type: \"channel\" or \"dm\", name:, member_count: }."
      option :outcome, :string, doc: "sent renders the sent receipt; cancelled renders nothing."
      option :undo_grace_period, :integer, default: 5000, doc: "Milliseconds Undo stays open after Send."
      option :sent_at, ActiveModel::Type::Value.new, doc: "When it was sent, a Time, for the receipt; now by default."

      validates :channel, inclusion: { in: CHANNELS }
      validates :outcome, inclusion: { in: OUTCOMES }, allow_blank: true

      part "tool-ui-message-draft", "The article root; data-state is review, sending or sent"
      part "tool-ui-message-draft-card", "The bordered card holding the header and the body"
      part "tool-ui-message-draft-body", "The message text, clamped until Read more"
      part "tool-ui-message-draft-actions", "Cancel and Send, the undo countdown, or the sent receipt"

      def render? = outcome != "cancelled"

      private

      def email? = channel == :email
      def sent? = outcome == "sent"
      def state = sent? ? "sent" : "review"

      def instance_id = @instance_id ||= poetry_instance_id("tool-ui-message-draft")
      def title_id = "#{instance_id}-title"

      def grace_seconds = (undo_grace_period.to_i / 1000.0).ceil

      # A first guess at whether the body overflows 280px (about twelve
      # lines of 60 characters); the controller measures and corrects it.
      def collapsible?
        lines = body.to_s.split("\n", -1).sum { |line| [ (line.length / 60.0).ceil, 1 ].max }
        lines > 12
      end

      def recipients(list)
        list = Array(list).map(&:to_s).reject(&:blank?)
        [ list.first(MAX_VISIBLE).join(", "), list.size - MAX_VISIBLE ]
      end

      def recipient_rows
        [ [ "To", to, false ], [ "Cc", cc, false ], [ "Bcc", bcc, true ] ].filter_map do |label, list, muted|
          shown, overflow = recipients(list)
          [ label, shown, overflow, muted ] if shown.present?
        end
      end

      def slack = target.to_h.with_indifferent_access
      def slack_channel? = slack[:type].to_s != "dm"
      def slack_label = slack_channel? ? "##{slack[:name]}" : "Message to @#{slack[:name]}"

      def member_count
        count = slack[:member_count]
        return unless slack_channel? && count.present?

        count.to_i.to_s.reverse.scan(/\d{1,3}/).join(",").reverse
      end

      def sent_time = (sent_at.presence || Time.current).strftime("%-l:%M %p")
    end
  end
end
