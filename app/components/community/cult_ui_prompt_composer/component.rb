# frozen_string_literal: true

module Community
  module CultUiPromptComposer
    # A message field for writing to an AI: a four-line textarea beside a
    # round avatar whose shader swirls, on a frame whose bottom rim glows
    # with three drifting gradient blobs over two faint orbs, with an
    # attach button and a round Send under a hairline. The placeholder
    # fades in letter by letter and again whenever the field is emptied;
    # the field grows with its text up to a ceiling. Send stays disabled
    # while the field is blank; Cmd/Ctrl+Enter sends and Enter alone breaks
    # the line. While loading the field is read-only with its text hidden,
    # "Sending…" fades in letter by letter over it, a spinner takes Send's
    # place and the avatar swirls and breathes faster; it also quickens for
    # a moment after each keystroke. Focus in the field brightens the rim.
    #
    # With url: the composer is a form that posts the field under name:;
    # either way a send dispatches community--cult-ui-prompt-composer:send
    # first (cancel it to keep the post back), and the attach button
    # dispatches :attach. loading: renders the loading state from the
    # server; after a post the composer shows it at once and keeps it until
    # the server renders the composer again (or the post fails).
    #
    # Adapted from cult-ui's prompt-composer (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original's inlined avatar is the cult-ui-ai-blob-warp item.
    #
    # @example A composer that posts to the chat's messages
    #   <%= cult_ui_prompt_composer(url: chat_messages_path(chat), name: "message[content]", attach: true) %>
    # @example While the reply is written
    #   <%= cult_ui_prompt_composer(url: chat_messages_path(chat), loading: chat.replying?) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_prompt_composer

      # The avatar's palette, as the composer's original passes it.
      AVATAR_COLORS = %w[#fda4af #0070f3 #fb923c #f472b6 #00d4ff].freeze
      # The avatar's shader speed at rest and while loading.
      REST_SPEED = 1.15
      LOADING_SPEED = 3.45
      # The placeholder's letters: one every 18 ms, each fading in over 160 ms.
      PLACEHOLDER_STAGGER = 0.018
      # The loading line's defaults, in seconds.
      LOADING_STAGGER = 0.038
      LOADING_CHAR_DURATION = 0.36

      AGENT_RULES = [
        "url: is where the form posts the field, named name: (\"message\"); without url: there is no form and " \
        "the community--cult-ui-prompt-composer:send event (detail.value) is the whole of a send.",
        "Render loading: true from your own record while the reply is written. After a post the composer shows " \
        "Sending… at once and keeps it until the server renders the composer again, so answer the post by " \
        "rendering it (a Turbo Stream replace or a morph) and render it without loading: when the reply is done.",
        "attach: true shows the paperclip, which only dispatches community--cult-ui-prompt-composer:attach for " \
        "the host's own picker.",
        "Cmd/Ctrl+Enter sends and Enter alone breaks the line; Send is disabled while the field is blank."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-prompt-composer" do
            register
            value :loading
            value :auto_grow
            value :max_height
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :surface do
          controller :"community--cult-ui-prompt-composer" do
            target :surface
            action :submit, on: :submit
            action :settled, on: :"turbo:submit-end"
          end
        end
        on :field do
          controller :"community--cult-ui-prompt-composer" do
            target :field
            action :changed, on: :input
            action :keydown, on: :keydown
          end
        end
        on :send do
          controller :"community--cult-ui-prompt-composer" do
            target :send
            action :press, on: :click
          end
        end
        on :attach do
          controller :"community--cult-ui-prompt-composer" do
            target :attach
            action :attach, on: :click
          end
        end
      end

      option :url, :string, doc: "Where the form posts the field; without it there is no form and the send event is the send."
      option :name, :string, default: "message", doc: "The field's param key."
      option :value, :string, doc: "A draft to open with."
      option :placeholder, :string, default: "Write a prompt…", doc: "The hint spelled in, letter by letter, while the field is blank."
      option :label, :string, doc: "The field's accessible name; \"Message\" when blank."
      option :loading, :boolean, default: false,
                                 doc: "A reply is on its way: the field is read-only with its text hidden, the loading " \
                                      "line fades in over it, a spinner takes Send's place and the avatar quickens."
      option :loading_text, :string, default: "Sending…", doc: "The line spelled in while loading."
      option :loading_stagger, :float, default: LOADING_STAGGER, doc: "Seconds between the loading line's letters."
      option :loading_char_duration, :float, default: LOADING_CHAR_DURATION, doc: "Seconds each letter of the loading line takes to fade in."
      option :translucent, :boolean, default: false,
                                     doc: "A frosted fill the rim's blobs show through (always so while loading)."
      option :attach, :boolean, default: false, doc: "Shows the paperclip, which dispatches the attach event."
      option :disabled, :boolean, default: false, doc: "Disables the field, Send and the paperclip."
      option :rows, :integer, default: 4, doc: "The field's height in lines before it grows."
      option :auto_grow, :boolean, default: true, doc: "The field grows with its text up to max_height:, then scrolls."
      option :max_height, :integer, default: 280, doc: "The tallest the field grows, in pixels."

      validate :known_values

      part "cult-ui-prompt-composer", "The root, holding the state its layers read",
           states: {
             "data-loading" => { condition: "always - loading:, or a post on its way", values: %w[true false] },
             "data-empty" => { condition: "always - the field holds nothing but whitespace", values: %w[true false] },
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] },
             "data-typing" => "for 420 ms after each keystroke (controller-set): the avatar quickens"
           }
      part "cult-ui-prompt-composer-frame", "The 1px frame the rim shows through"
      part "cult-ui-prompt-composer-backdrop", "The two faint orbs behind the surface, clipped to the frame"
      part "cult-ui-prompt-composer-orb-a", "The pink orb, drifting over 18 seconds"
      part "cult-ui-prompt-composer-orb-b", "The cyan orb, drifting over 22 seconds"
      part "cult-ui-prompt-composer-veil", "The background's soft veil over the orbs"
      part "cult-ui-prompt-composer-rim", "The rim layer, clipped to the frame's corners"
      part "cult-ui-prompt-composer-glow", "The rim's bottom 58%: its opacity rises while the field has focus"
      part "cult-ui-prompt-composer-blob-primary", "The widest blob, travelling over 6 seconds"
      part "cult-ui-prompt-composer-blob-secondary", "The warm blob, travelling over 5 seconds"
      part "cult-ui-prompt-composer-blob-tertiary", "The cool blob, travelling over 4 seconds"
      part "cult-ui-prompt-composer-surface", "The surface: the form with url:, else a div; aria-busy while loading"
      part "cult-ui-prompt-composer-row", "The avatar beside the field"
      part "cult-ui-prompt-composer-field-box", "The field and the lines spelled over it"
      part "cult-ui-prompt-composer-field", "The textarea"
      part "cult-ui-prompt-composer-placeholder", "The placeholder's letters, shown while the field is blank"
      part "cult-ui-prompt-composer-loading-line", "The loading line's letters, shown while loading"
      part "cult-ui-prompt-composer-loading-label", "The loading line for screen readers, visually hidden"
      part "cult-ui-prompt-composer-letter", "One letter, fading in after the ones before it"
      part "cult-ui-prompt-composer-footer", "The row under the hairline: the paperclip and Send"
      part "cult-ui-prompt-composer-trailing", "The round slot Send and the spinner share"
      part "cult-ui-prompt-composer-spinner", "The round slot's spinner, shown in Send's place while loading"
      part "cult-ui-prompt-composer-spinner-icon", "The turning ring"
      part "cult-ui-prompt-composer-send-slot", "Send's place, hidden while loading"

      # The root: the state the stylesheet reads, and the wiring.
      def root_attributes
        super("data-loading" => loading.to_s, "data-empty" => blank?.to_s, "data-translucent" => translucent.to_s)
      end

      private

      def blank? = value.to_s.strip.empty?

      def can_send? = !blank? && !loading && !disabled

      def field_id = @field_id ||= "#{poetry_instance_id("cult-ui-prompt-composer")}-field"

      def accessible_label = label.presence || t("community.cult_ui_prompt_composer.label", default: "Message")

      def send_label = t("community.cult_ui_prompt_composer.send", default: "Send message")

      def attach_label = t("community.cult_ui_prompt_composer.attach", default: "Attach file")

      def surface_attributes
        attrs = {}
        attrs["aria-busy"] = "true" if loading
        element_attributes(:surface, attrs)
      end

      def field_attributes
        attrs = { "id" => field_id, "rows" => rows, "placeholder" => placeholder, "aria-label" => accessible_label }
        attrs["readonly"] = true if loading
        attrs["disabled"] = true if disabled
        element_attributes(:field, attrs)
      end

      # The avatar: the composer's palette and its ring-and-shadow frame,
      # at the speed for the state the server renders.
      def avatar
        Community::CultUiAiBlobWarp::Component.new(
          colors: AVATAR_COLORS, speed: loading ? LOADING_SPEED : REST_SPEED, class: css(:avatar)
        )
      end

      # A line spelled in letter by letter: each letter waits for the ones
      # before it. Whitespace between the spans would print as spaces.
      def letters(part, text, stagger, duration: nil)
        attrs = { "aria-hidden" => "true" }
        attrs["style"] = "--cult-ui-prompt-composer-letter-duration: #{seconds(duration)}" if duration
        spans = text.to_s.each_char.with_index.map do |char, index|
          delay = index.zero? ? {} : { "style" => "animation-delay: #{seconds(index * stagger)}" }
          element_tag(:span, char, **element_attributes(:letter, delay))
        end
        element_tag(:span, safe_join(spans), **element_attributes(part, attrs))
      end

      def placeholder_letters = letters(:placeholder, placeholder, PLACEHOLDER_STAGGER)

      def loading_letters
        duration = loading_char_duration unless loading_char_duration == LOADING_CHAR_DURATION
        letters(:loading_line, loading_text, loading_stagger, duration: duration)
      end

      def seconds(value) = "#{value.to_f.round(4)}s"

      # The original's spinner: a faint full ring under a short arc.
      def spinner_svg
        ring = { "cx" => "12", "cy" => "12", "r" => "9", "fill" => "none", "stroke" => "currentColor", "stroke-width" => "2.25" }
        element_tag(:svg, safe_join([
                      element_tag(:circle, "", **ring, "class" => css(:spinner_track)),
                      element_tag(:circle, "", **ring, "stroke-dasharray" => "14 42", "stroke-linecap" => "round")
                    ]), "class" => css(:spinner_svg), "viewBox" => "0 0 24 24", "aria-hidden" => "true", "focusable" => "false")
      end

      def attach_button
        render(Poetry::Ui::Button::Component.new(
                 variant: :ghost, size: :"icon-lg", label: attach_label, disabled: disabled || loading,
                 class: css(:attach), **stimulus_attributes_for(:attach)
               )) { render Poetry::Ui::Icon::Component.new(name: :paperclip, class: css(:icon)) }
      end

      def send_button
        render(Poetry::Ui::Button::Component.new(
                 type: url.present? ? :submit : :button, size: :"icon-lg", label: send_label, disabled: !can_send?,
                 class: css(:send), **stimulus_attributes_for(:send)
               )) { render Poetry::Ui::Icon::Component.new(name: :send, class: css(:icon)) }
      end

      def known_values
        errors.add(:rows, "must be at least 1") unless rows.to_i >= 1
        errors.add(:max_height, "must be above 0") unless max_height.to_i.positive?
        errors.add(:loading_stagger, "cannot be below 0") if loading_stagger.to_f.negative?
        errors.add(:loading_char_duration, "cannot be below 0") if loading_char_duration.to_f.negative?
      end
    end
  end
end
