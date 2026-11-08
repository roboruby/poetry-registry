# frozen_string_literal: true

module Community
  module AssistantUiQuote
    # Quoting message text, in three pieces. piece: :block shows the quote a
    # user message carries (a small quote icon and the text, italic, two
    # lines at most). piece: :toolbar is the floating Quote button that
    # appears above a text selection inside one message of a thread; its
    # Quote button dispatches `assistant-ui-quote:set` with {text,
    # message_id} on window. piece: :composer is the preview inside the
    # host's composer form: the quoted text, a dismiss button and the hidden
    # fields quote[text] and quote[message_id] that post with the message.
    # A quote is {text:, message_id:} (string keys work too).
    #
    # Adapted from assistant-ui's quote (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A thread with the toolbar, and its composer
    #   <div class="relative">
    #     <% @messages.each do |message| %> <div id="message_<%= message.id %>" data-role="..."> ... </div> <% end %>
    #     <%= assistant_ui_quote(piece: :toolbar) %>
    #   </div>
    #   <%= form_with url: messages_path do |form| %>
    #     <%= assistant_ui_quote(piece: :composer, quote: @draft_quote) %>
    #     <%= form.text_area :text %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_quote

      PIECES = %i[block toolbar composer].freeze
      CONTROLLER = "community--assistant-ui-quote"

      AGENT_RULES = [
        "quote: is {text:, message_id:} (string keys work too). piece: :block renders it in a user message; " \
        "piece: :composer goes inside the composer form and posts quote[text] and quote[message_id], hidden while quote: is nil.",
        "piece: :toolbar goes inside the thread container, beside messages whose roots carry id message_<id> and data-role; " \
        "it shows over a selection inside one message and dispatches assistant-ui-quote:set on window."
      ].freeze

      option :piece, :symbol, default: :block, doc: "block (a message's quote), toolbar (the selection toolbar) or composer (the composer's preview)."
      option :quote, ActiveModel::Type::Value.new, doc: "The quote, {text:, message_id:}; nil hides the composer preview."
      option :scope, :string, doc: "A CSS selector for the thread the toolbar watches; by default the toolbar's parent element."
      option :label, :string, default: "Quote", doc: "The toolbar button's label."

      validates :piece, inclusion: { in: PIECES }

      part "assistant-ui-quote", "The piece's root",
           states: { "data-piece" => { condition: "always", values: %w[block toolbar composer] } }
      part "assistant-ui-quote-icon", "The quote glyph"
      part "assistant-ui-quote-text", "The quoted text"
      part "assistant-ui-quote-button", "The toolbar's Quote button"
      part "assistant-ui-quote-dismiss", "The composer preview's dismiss button"

      # Raises for a block without its quote.
      # @api private
      def before_render
        raise ArgumentError, "assistant_ui_quote(piece: :block) needs quote:" if piece == :block && quote_text.blank?
      end

      # The piece.
      # @api private
      def call
        case piece
        when :toolbar then toolbar
        when :composer then composer
        else block
        end
      end

      private

      def quote_hash
        @quote_hash ||= quote.present? ? quote.to_h.with_indifferent_access : {}.with_indifferent_access
      end

      def quote_text = quote_hash[:text].to_s

      def quote_message_id = quote_hash[:message_id].to_s

      def icon(name, element)
        render(Poetry::Ui::Icon::Component.new(name:, class: css(element), "aria-hidden": "true",
                                               data: { slot: "assistant-ui-quote-icon" }))
      end

      # QuoteBlock: the icon and the clamped italic text.
      def block
        element_tag(:div, **root_attributes("data-piece" => "block")) do
          safe_join([ icon(:quote, :block_icon),
                      content_tag(:p, quote_text, class: css(:block_text), data: { slot: "assistant-ui-quote-text" }) ])
        end
      end

      # SelectionToolbar: hidden until the controller finds a selection in
      # one message; its button keeps the selection on mousedown.
      def toolbar
        attrs = { "data-piece" => "toolbar", "role" => "toolbar", "aria-label" => "Selected text", "hidden" => true,
                  "data-controller" => CONTROLLER,
                  "data-#{CONTROLLER}-piece-value" => "toolbar",
                  "data-action" => "mousedown->#{CONTROLLER}#hold" }
        attrs["data-#{CONTROLLER}-scope-value"] = scope if scope.present?
        element_tag(:div, **root_attributes(attrs)) do
          render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :sm, class: css(:button),
                                                   data: { slot: "assistant-ui-quote-button",
                                                           action: "click->#{CONTROLLER}#quote" })) do
            safe_join([ icon(:quote, :button_icon), label ])
          end
        end
      end

      # ComposerQuotePreview: the text, the hidden fields (disabled while
      # empty, so a dismissed quote never posts) and the dismiss button.
      def composer
        empty = quote_text.blank?
        attrs = { "data-piece" => "composer", "data-controller" => CONTROLLER,
                  "data-#{CONTROLLER}-piece-value" => "composer",
                  "data-#{CONTROLLER}-text-value" => quote_text,
                  "data-#{CONTROLLER}-message-id-value" => quote_message_id }
        attrs["hidden"] = true if empty
        element_tag(:div, **root_attributes(attrs)) do
          safe_join([
            icon(:quote, :composer_icon),
            content_tag(:p, quote_text, class: css(:composer_text),
                                        data: { slot: "assistant-ui-quote-text", "#{CONTROLLER}-target": "text" }),
            hidden_field_tag("quote[text]", quote_text, id: nil, disabled: empty,
                                                        data: { "#{CONTROLLER}-target": "textField" }),
            hidden_field_tag("quote[message_id]", quote_message_id, id: nil, disabled: empty,
                                                                   data: { "#{CONTROLLER}-target": "messageField" }),
            render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-xs", label: "Dismiss quote", class: css(:dismiss),
                                                     data: { slot: "assistant-ui-quote-dismiss",
                                                             action: "click->#{CONTROLLER}#dismiss" })) do
              icon(:x, :dismiss_icon)
            end
          ])
        end
      end
    end
  end
end
