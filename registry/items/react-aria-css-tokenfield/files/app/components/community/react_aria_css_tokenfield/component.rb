# frozen_string_literal: true

module Community
  module ReactAriaCssTokenfield
    # A text field whose text carries inline tokens: every run the
    # pattern matches (by default #hashtags and @usernames followed by a
    # space) renders as a pill inside the typing surface. The server
    # paints the tokens; in the browser the field re-tokenizes as you
    # type, keeps the caret, deletes a token whole with Backspace or
    # Delete, selects one on click, and marks the tokens a selection
    # covers. The plain text posts through a hidden input when name: is
    # set and the field is enabled: a disabled field posts nothing, as a
    # disabled control never does. Label and description come from
    # Poetry's Field.
    #
    # Adapted from React Aria's CSS TokenField (Apache-2.0, copyright
    # notice that is included in or attached to the work, Adobe),
    # https://github.com/adobe/react-spectrum.
    #
    # @example Hashtags and mentions in a message
    #   <%= react_aria_css_tokenfield(label: "Message", allows_newlines: true, name: "post[body]",
    #                                 value: "Shipping @poetry today #rails ") %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_tokenfield

      # React Aria's own example pattern: a # or @ run between whitespace.
      # It is read by Ruby and by JavaScript, so keep to the syntax both share.
      DEFAULT_PATTERN = '(?<=[\s\u200B]|^)[#@][^\s\u200B]+(?=[\s\u200B])'

      AGENT_RULES = [
        "value: is plain text; the tokens are the runs pattern: matches. pattern: is a regular expression " \
        "source both Ruby and JavaScript read (lookbehind, classes, \\uHHHH escapes).",
        "name: posts the plain text through a hidden input (not while disabled:); the controller dispatches " \
        "community--react-aria-css-tokenfield:change with { value } and, single-line, :submit on Enter.",
        "Name the field: label: shows a label, aria_label: names it without one."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-tokenfield" do
            register
            value :pattern
            value :multiline, from: :allows_newlines
            value :disabled
          end
        end
        on :input do
          controller :"community--react-aria-css-tokenfield" do
            target :input
            action :input, on: :input
            action :keydown, on: :keydown
            action :paste, on: :paste
            action :drop, on: :drop
            action :composed, on: :compositionend
            action :pick, on: :click
          end
        end
        on(:hidden) { controller(:"community--react-aria-css-tokenfield") { target :hidden } }
      end

      option :value, :string, default: "", doc: "The initial text; runs the pattern matches render as tokens."
      option :pattern, :string, default: DEFAULT_PATTERN,
                                doc: "The regular expression source a token matches, read by Ruby and JavaScript."
      option :label, :string, doc: "The visible label."
      option :aria_label, :string, doc: "The accessible name when there is no visible label."
      option :description, :string, doc: "The help text under the field."
      option :placeholder, :string, doc: "Shown while the field is empty."
      option :allows_newlines, :boolean, default: false, doc: "Enter adds a line instead of submitting; the field grows taller."
      option :disabled, :boolean, default: false, doc: "The text shows but cannot be edited."
      option :name, :string, doc: "Posts the plain text through a hidden input of this name."

      part "react-aria-css-tokenfield", "The root, holding the field and the controller"
      part "react-aria-css-tokenfield-input", "The typing surface (role=textbox, contenteditable)",
           states: { "data-disabled" => { condition: "disabled: is set" } }
      part "react-aria-css-tokenfield-token", "One token pill (contenteditable=false)",
           states: { "data-selected" => { condition: "a selection covers it (the controller writes it)" } }

      private

      def input_id = @input_id ||= poetry_instance_id("react-aria-css-tokenfield")

      # The text split into text and token runs, as the controller splits it.
      def segments
        text = value.to_s
        regex = Regexp.new(pattern)
        runs = []
        at = 0
        text.to_enum(:scan, regex).each do
          from, to = Regexp.last_match.offset(0)
          next if to == from

          runs << [ :text, text[at...from] ] if from > at
          runs << [ :token, text[from...to] ]
          at = to
        end
        runs << [ :text, text[at..] ] if at < text.length
        runs
      end

      def editor_body
        safe_join(segments.map do |type, run|
          next run if type == :text

          element_tag(:span, run, contenteditable: "false", data: { slot: "react-aria-css-tokenfield-token" }, class: css(:token))
        end)
      end

      def editor_attributes(field)
        attrs = {
          role: "textbox",
          contenteditable: disabled ? "false" : "true",
          spellcheck: "false",
          "aria-multiline": allows_newlines.to_s,
          "aria-disabled": (disabled ? "true" : nil),
          "aria-label": (label.present? ? nil : aria_label),
          "aria-placeholder": placeholder,
          tabindex: (disabled ? nil : "0"),
          class: css(:input),
          data: { slot: "react-aria-css-tokenfield-input", placeholder:, disabled: (disabled ? "" : nil) }.compact
        }.compact
        attrs.merge(field.control_attributes, stimulus_attributes_for(:input))
      end
    end
  end
end
