# frozen_string_literal: true

module Community
  module MagicuiTypingAnimation
    # Text typed out one character at a time. With words: it types each
    # word, pauses, deletes it and moves to the next, once through or in a
    # loop. A cursor (line, block or underscore) blinks beside the text and
    # leaves when the typing is done. The server renders the finished text
    # and the controller replays the typing; screen readers get the text
    # whole, and reduced motion keeps it as rendered.
    #
    # Adapted from Magic UI's typing-animation (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original is a React
    # state machine over motion's useInView; the controller keeps its
    # phases and timings. The original's extra motion props are not carried.
    #
    # @example A headline
    #   <%= magicui_typing_animation(text: "Ship faster", as: :h1, class: "text-4xl font-bold") %>
    # @example Cycling words
    #   <%= magicui_typing_animation(words: %w[fast simple Ruby], loop: true) %>
    class Component < Poetry::Core::Component
      helper :magicui_typing_animation

      TAGS = %i[article div h1 h2 h3 h4 h5 h6 li p section span].freeze
      CURSORS = { line: "|", block: "▌", underscore: "_" }.freeze

      AGENT_RULES = [
        "text: types one string; words: types each word in turn (it overrides text:). The finished text is server-rendered.",
        "Times are milliseconds: duration: (or type_speed:) per character, delete_speed: defaults to half of that, pause_delay: between words, delay: before starting."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-typing-animation" do
            register
            value :words, from: :words_json
            value :type_speed, from: :typing_speed
            value :delete_speed, from: :deleting_speed
            value :delay
            value :pause_delay
            value :loop
            value :start_on_view
          end
        end
        on :text do
          controller(:"community--magicui-typing-animation") { target :text }
        end
        on :cursor do
          controller(:"community--magicui-typing-animation") { target :cursor }
        end
      end

      option :text, :string, doc: "The text to type."
      option :words, ActiveModel::Type::Value.new, doc: "A list of words to type, delete and replace in turn."
      option :duration, :integer, default: 100, doc: "Milliseconds per typed character."
      option :type_speed, :integer, doc: "Milliseconds per typed character; overrides duration:."
      option :delete_speed, :integer, doc: "Milliseconds per deleted character; half the typing speed when blank."
      option :delay, :integer, default: 0, doc: "Milliseconds before the first character."
      option :pause_delay, :integer, default: 1000, doc: "Milliseconds a finished word stays before it is deleted."
      option :loop, :boolean, default: false, doc: "Cycle through the words forever."
      option :as, :symbol, default: :span, doc: "The element: span, div, p, h1 to h6, li, article or section."
      option :start_on_view, :boolean, default: true, doc: "Wait until 30% of the text is on screen."
      option :show_cursor, :boolean, default: true, doc: "Show the cursor while typing."
      option :blink_cursor, :boolean, default: true, doc: "Blink the cursor."
      option :cursor_style, :symbol, default: :line, doc: "The cursor: line, block or underscore."

      validates :as, inclusion: { in: TAGS }
      validates :cursor_style, inclusion: { in: CURSORS.keys }

      part "magicui-typing-animation", "The text element"
      part "magicui-typing-animation-text", "The typed text, aria-hidden; a visually hidden copy carries the whole text"
      part "magicui-typing-animation-cursor", "The cursor"

      def call
        element_tag(as, **root_attributes) do
          safe_join([
            element_tag(:span, finished, **element_attributes(:text, { "aria-hidden" => "true" })),
            (element_tag(:span, CURSORS.fetch(cursor_style), **element_attributes(:cursor, { "aria-hidden" => "true", "class" => cursor_classes, "hidden" => cursor_hidden })) if cursor_shown?),
            element_tag(:span, finished, class: "sr-only")
          ].compact)
        end
      end

      def root_attributes
        attrs = super
        attrs["class"] = "inline-block #{attrs["class"]}".strip if as == :span
        attrs
      end

      private

      def list = Array(words.presence || (text.present? ? [ text ] : []))

      # The text a finished animation shows: the last word, or the first
      # of a loop, which never finishes.
      def finished = loop ? list.first.to_s : list.last.to_s

      # The cursor is there for one line too, as the original's: it shows
      # while the text is being typed and leaves when it is done.
      def cursor_shown? = show_cursor && list.any?

      # The finished text a one-pass animation renders has no cursor (the
      # original's last frame); the controller shows it while it types. A
      # loop never finishes, so its cursor always shows.
      def cursor_hidden = (true unless loop)

      def cursor_classes = [ css(:cursor), (css(:blink) if blink_cursor) ].compact.join(" ")

      def words_json = list.to_json
      def typing_speed = type_speed || duration
      def deleting_speed = delete_speed || (typing_speed / 2.0).round
    end
  end
end
