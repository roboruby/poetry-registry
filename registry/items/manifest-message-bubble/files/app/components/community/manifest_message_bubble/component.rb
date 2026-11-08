# frozen_string_literal: true

module Community
  module ManifestMessageBubble
    # One chat message: the sender's avatar beside a rounded bubble, with
    # the time and, on your own messages, a sent, delivered or read tick
    # below. Four variants: text, image (a shared photo with an optional
    # caption), voice (a play button, a progress bar and the length) and
    # reactions (emoji counts you toggle, and a picker that adds one).
    # Your own messages (own: true) sit on the right in the primary colour
    # with no avatar.
    #
    # Adapted from Manifest UI's message-bubble (MIT, Copyright (c) 2026
    # MNFST, Inc), https://github.com/mnfst/manifest.
    #
    # @example A reply you sent
    #   <%= manifest_message_bubble(text: "On my way!", time: "10:31 AM", own: true, status: :read) %>
    # @example A message with reactions
    #   <%= manifest_message_bubble(variant: :reactions, text: "We shipped!", avatar_fallback: "T",
    #                               reactions: [{ emoji: "🎉", count: 5 }]) %>
    class Component < Poetry::Core::Component
      helper :manifest_message_bubble

      VARIANTS = %i[text image voice reactions].freeze
      STATUSES = %i[sent delivered read].freeze
      EMOJIS = %w[❤️ 👍 👎 😂 😮 😢 🎉 🔥 👏 💯].freeze

      AGENT_RULES = [
        "variant: picks the bubble: :text, :image (image: plus an optional text: caption), :voice (duration:, audio_src:) or :reactions (reactions:).",
        "own: true is the viewer's own message: right-aligned, primary colour, no avatar, and status: shows its tick.",
        "Reacting dispatches community--manifest-message-bubble:react with { emoji, reacted }; persist it from a listener."
      ].freeze

      CONTROLLER = :"community--manifest-message-bubble"

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :pick, on: :"poetry:menu:select"
            action :remorph, on: :"turbo:morph-element"
          end
        end
        on :audio do
          controller CONTROLLER do
            target :audio
            action :time_update, on: :timeupdate
            action :ended, on: :ended
          end
        end
        on :play do
          controller CONTROLLER do
            target :play
            action :toggle, on: :click
          end
        end
        on :progress do
          controller(CONTROLLER) { target :progress }
        end
        on :clock do
          controller(CONTROLLER) { target :clock }
        end
        on :reaction do
          controller CONTROLLER do
            target :reaction
            action :react, on: :click
          end
        end
        on :picker do
          controller(CONTROLLER) { target :picker }
        end
      end

      option :variant, :symbol, default: :text, doc: "The bubble: text, image, voice or reactions."
      option :text, :string, doc: "The message text; on an image, its caption."
      option :image, :string, doc: "The shared photo's URL (variant: :image)."
      option :avatar_url, :string, doc: "The sender's avatar image; the fallback letter shows without it or if it fails."
      option :avatar_fallback, :string, doc: "The letter shown when there is no avatar image. Without it no avatar renders."
      option :author, :string, doc: "The sender's name, the avatar's accessible name."
      option :time, :string, doc: "When it was sent, as shown (\"10:30 AM\")."
      option :own, :boolean, default: false, doc: "The viewer's own message: right-aligned in the primary colour, no avatar."
      option :status, :symbol, doc: "Delivery on your own messages: sent, delivered or read."
      option :duration, :string, doc: "The voice message's length, as shown (\"0:42\")."
      option :audio_src, :string, doc: "The voice message's audio file."
      option :reactions, ActiveModel::Type::Value.new, default: [].freeze,
                         doc: "The reactions so far: an array of { emoji:, count: } hashes."

      validates :variant, inclusion: { in: VARIANTS }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true

      part "manifest-message-bubble", "The row: avatar and message column"
      part "manifest-message-bubble-body", "The bubble itself"
      part "manifest-message-bubble-meta", "The time and the delivery tick"
      part "manifest-message-bubble-reactions", "The reaction chips and the picker"
      part "manifest-message-bubble-player", "The voice message's play button, progress and clock"

      private

      def avatar? = !own && avatar_fallback.present?

      def tick? = own && status.present?

      def tick_icon = status == :sent ? :check : :"check-check"

      # Every emoji a chip can show: the given reactions first, then the
      # picker's, hidden at zero until someone picks them.
      def chips
        given = Array(reactions).map { |r| { emoji: (r[:emoji] || r["emoji"]).to_s, count: (r[:count] || r["count"]).to_i } }
        given + (EMOJIS - given.map { |r| r[:emoji] }).map { |emoji| { emoji:, count: 0 } }
      end

      def chip_label(emoji, count)
        "Add #{emoji} reaction, #{count} #{count == 1 ? "reaction" : "reactions"}"
      end
    end
  end
end
