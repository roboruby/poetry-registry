# frozen_string_literal: true

module Community
  module AssistantUiElementsCanvasSplit
    # A canvas: the thread steps aside and the document takes the room. A
    # paper panel holds the conversation in a narrow column and the document
    # beside it (stacked under each other in a narrow container, side by side
    # at @xl with a 15rem thread and a fixed height). The document's header
    # carries a file icon, the title, the version, a saved or editing label,
    # a copy button and a close control; its body holds the lines, each
    # fading up as it arrives, and a pulsing caret while writing: is true.
    #
    # The server renders every message and line; the host streams more by
    # Turbo Stream (pass id: to with_message and with_line for stable DOM
    # ids) and flips writing: and saved: when the work ends. The root's
    # data-status is "running" while writing. The copy button writes the
    # body's text to the clipboard in the browser; copy: false disables it.
    # close_url: makes the close control a link there; without it the
    # control is disabled, as the original's is without onClose.
    #
    # Adapted from @assistant-ui/elements-canvas-split (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Composes assistant-ui-elements-surfaces for the paper, field, ghost
    # button and mono classes.
    #
    # @example
    #   <%= assistant_ui_elements_canvas_split(title: "Launch plan", version: 2, saved: true, close_url: thread_path) do |canvas| %>
    #     <% canvas.with_message(speaker: "user") { "Draft a launch plan" } %>
    #     <% canvas.with_message(speaker: "assistant") { "Here is a first pass." } %>
    #     <% canvas.with_line(heading: true) { "Launch plan" } %>
    #     <% canvas.with_line { "Ship the beta on Monday." } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_canvas_split

      CONTROLLER = :"community--assistant-ui-elements-canvas-split"
      SPEAKERS = %w[user assistant].freeze

      AGENT_RULES = [
        "with_message(speaker: \"user\" | \"assistant\") { text } fills the thread column; with_line(heading: false) { text } " \
        "fills the document body, in order. Pass id: to either for a stable DOM id a Turbo Stream can target.",
        "The server sets writing: (the caret, data-status running) and saved: (saved or editing); replace the canvas or " \
        "append lines by Turbo Stream as the document is written.",
        "close_url: is where the close control links; leave it out and the control is disabled. copy: false disables copy."
      ].freeze

      use_stimulus do
        on :root do
          controller(CONTROLLER, if: :copy) { register }
        end
        on :body do
          controller(CONTROLLER, if: :copy) { target :body }
        end
        on :copy do
          controller(CONTROLLER, if: :copy) { action :copy, on: "click" }
        end
      end

      option :title, :string, required: true, doc: "The document's title, in the header and the copy button's name."
      option :version, :integer, default: 1, doc: "The document's version, shown as v<version>."
      option :saved, :boolean, default: false, doc: "true shows \"saved\" with a check; false shows \"editing\"."
      option :writing, :boolean, default: false, doc: "Shows the pulsing caret after the last line; the root's data-status is running."
      option :close_url, :string, doc: "Where the close control links; without it the control is disabled."
      option :copy, :boolean, default: true, doc: "false disables the copy button."

      renders_many :messages,
                   doc: "One thread message: speaker: \"user\" or \"assistant\", id: and class: optional; the block is its text.",
                   renders: lambda { |speaker:, **attrs, &block|
                     speaker = speaker.to_s
                     raise ArgumentError, "message speaker: must be one of #{SPEAKERS.join(", ")}" unless SPEAKERS.include?(speaker)

                     message_list << { speaker: speaker, attrs: attrs, block: block }
                     nil
                   }

      renders_many :lines,
                   doc: "One document line: heading: true for the title line, id: and class: optional; the block is its text.",
                   renders: lambda { |heading: false, **attrs, &block|
                     line_list << { heading: heading ? true : false, attrs: attrs, block: block }
                     nil
                   }

      part "assistant-ui-elements-canvas-split", "The paper panel, an @container",
           states: { "data-status" => { condition: "always", values: %w[running complete] } }
      part "assistant-ui-elements-canvas-split-thread", "The thread column (a row above the document under @xl)"
      part "assistant-ui-elements-canvas-split-message", "One message",
           states: { "data-speaker" => { condition: "always", values: SPEAKERS } }
      part "assistant-ui-elements-canvas-split-document", "The document column"
      part "assistant-ui-elements-canvas-split-header", "The document's header bar"
      part "assistant-ui-elements-canvas-split-copy", "The copy button"
      part "assistant-ui-elements-canvas-split-close", "The close control: a link to close_url:, or a disabled button"
      part "assistant-ui-elements-canvas-split-body", "The document body, scrolling at @xl"
      part "assistant-ui-elements-canvas-split-line", "One document line",
           states: { "data-heading" => "the line is a heading" }
      part "assistant-ui-elements-canvas-split-caret", "The writing caret"

      def root_attributes
        super("data-status" => writing ? "running" : "complete")
      end

      # @api private
      def before_render
        content
      end

      private

      def message_list = (@message_list ||= [])

      def line_list = (@line_list ||= [])

      def item_attributes(item, part, variant)
        attrs = item[:attrs].transform_keys(&:to_s)
        extra = attrs.delete("class")
        own = part == :message ? { "data-speaker" => item[:speaker] } : {}
        own["data-heading"] = "" if part == :line && item[:heading]
        element_attributes(part, attrs.merge(own).merge("class" => css(variant, class: extra)))
      end

      def copy_attributes
        attrs = { "type" => "button", "aria-label" => "Copy #{title}" }
        attrs["disabled"] = "disabled" unless copy
        element_attributes(:copy, attrs)
      end

      def close_attributes
        attrs = { "aria-label" => "Close the canvas" }
        if close_url.present?
          attrs["href"] = close_url
        else
          attrs["type"] = "button"
          attrs["disabled"] = "disabled"
        end
        element_attributes(:close, attrs)
      end
    end
  end
end
