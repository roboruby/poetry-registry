# frozen_string_literal: true

module Community
  module MagicuiTerminal
    # A terminal window: three window dots over a rule, then a monospace
    # session of lines. A typing line types itself out a character at a
    # time; an animated line fades in from just above. In a sequence (the
    # default) the lines play one after another, each starting when the
    # last finishes, once the terminal scrolls into view. The server
    # renders every line in full, so the page reads right before any
    # script runs and for a screen reader; the controller empties the
    # lines and plays them back. Reduced motion, a Turbo cache preview
    # and a restore visit show the finished session at once.
    #
    # Adapted from Magic UI's terminal (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A command and its output
    #   <%= magicui_terminal do |terminal| %>
    #     <% terminal.with_typing_animation("> bundle install") %>
    #     <% terminal.with_animated_span(class: "text-success") { "Bundle complete!" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_terminal

      TAGS = %i[article div h1 h2 h3 h4 h5 h6 li p section span].freeze

      AGENT_RULES = [
        "Lines play in the order they are declared: with_typing_animation(text) types a plain-text line; " \
        "with_animated_span { ... } fades in a block (markup allowed).",
        "In a sequence (the default) each line starts when the one before it ends and delay: is ignored; " \
        "sequence: false lets each line keep its own delay: and start_on_view:.",
        "Colour a line with a token class (text-success, text-info, text-muted-foreground), never a raw palette class."
      ].freeze


      use_stimulus do
        on :root do
          controller :"community--magicui-terminal", if: :animate do
            register
            value :sequence
            value :start_on_view
          end
        end
        on :typing do
          controller(:"community--magicui-terminal", if: :animate) { target :item }
        end
        on :span do
          controller(:"community--magicui-terminal", if: :animate) { target :item }
        end
      end

      option :sequence, :boolean, default: true, doc: "Plays the lines one after another; false plays each on its own delay."
      option :start_on_view, :boolean, default: true, doc: "Waits for the terminal to scroll into view before the sequence starts."
      option :animate, :boolean, default: true, doc: "false shows the finished session with no motion."

      renders_many :typing_animations,
                   doc: "A line typed out a character at a time: the text (plain), duration: (ms per character, 60), " \
                        "delay: (ms, outside a sequence), start_on_view: (true), as: (span) and class:.",
                   renders: lambda { |text, duration: 60, delay: 0, start_on_view: true, as: :span, **attrs|
                     raise ArgumentError, "typing_animation as: must be one of #{TAGS.join(", ")}" unless TAGS.include?(as.to_sym)

                     lines << { kind: :typing, text: text.to_s, duration: Integer(duration), delay: Integer(delay),
                                start_on_view: start_on_view, as: as.to_sym, attrs: attrs }
                     nil
                   }

      renders_many :animated_spans,
                   doc: "A block that fades in from just above: delay: (ms, outside a sequence), " \
                        "start_on_view: (false) and class:; the block is its content.",
                   renders: lambda { |delay: 0, start_on_view: false, **attrs, &block|
                     lines << { kind: :span, delay: Integer(delay), start_on_view: start_on_view, attrs: attrs, block: block }
                     nil
                   }

      part "magicui-terminal", "The window: a rounded, bordered panel at most 32rem wide and 25rem tall"
      part "magicui-terminal-header", "The bar with the three window dots, over a rule"
      part "magicui-terminal-dot", "One window dot (destructive, warning, success)"
      part "magicui-terminal-body", "The pre the session sits in"
      part "magicui-terminal-code", "The grid of lines"
      part "magicui-terminal-typing", "A typing line",
           states: { "data-waiting" => "the line has not started yet", "data-typing" => "the line is typing" }
      part "magicui-terminal-typing-display", "The aria-hidden copy of a typing line that types"
      part "magicui-terminal-span", "An animated line",
           states: { "data-waiting" => "the line is hidden above its place until it starts" }

      # @api private
      def before_render
        content
        raise ArgumentError, "MagicuiTerminal requires at least one typing_animation or animated_span" if lines.empty?
      end

      private

      DOTS = %i[dot_destructive dot_warning dot_success].freeze

      def lines
        @lines ||= []
      end

      def line_attributes(line, part)
        attrs = line[:attrs].transform_keys(&:to_s)
        extra = attrs.delete("class")
        data = { "data-delay" => line[:delay].to_s, "data-start-on-view" => line[:start_on_view] ? "true" : "false" }
        data["data-duration"] = line[:duration].to_s if line[:kind] == :typing
        element_attributes(part, attrs.merge(data).merge("class" => css(part, class: extra)))
      end
    end
  end
end
