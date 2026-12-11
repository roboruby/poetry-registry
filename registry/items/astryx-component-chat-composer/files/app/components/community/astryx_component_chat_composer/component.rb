# frozen_string_literal: true

module Community
  module AstryxComponentChatComposer
    # The message entry of a chat: a raised, rounded body holding an
    # optional header row (actions at its start, context such as a
    # context-window meter at its end), the field, and a footer row with
    # the host's actions at its start and Send at its end. A drawer slot
    # sits before the body (attachments, context chips) and an error or a
    # warning shows in a bar tucked behind the body, before or after it.
    #
    # The form, the field, the menus and Send/Stop are Poetry's composer,
    # drawn flat inside the body so the body is the one surface: Enter
    # sends, Shift+Enter breaks the line, nothing is sent while the field
    # is blank, and with_menu opens a list while the word typed starts
    # with its trigger. status: :running shows Stop, which posts to
    # stop_url:; poetry_composer_action(id:, status:) redraws that slot.
    # A click on the body's empty space puts the caret in the field, and
    # keyboard focus in the field rings the whole body where a pointer's
    # does not.
    #
    # Adapted from Astryx's ChatComposer, with its default ChatComposerInput
    # and ChatSendButton (MIT, Copyright (c) 2026 Meta Platforms, Inc.),
    # https://github.com/meta/astryx, packages/core/src/Chat/ChatComposer.tsx,
    # ChatComposerInput.tsx and ChatSendButton.tsx at v0.7.22.
    #
    # @example A composer with footer actions
    #   <%= astryx_component_chat_composer(id: "composer", url: messages_path) do |composer| %>
    #     <% composer.with_footer_actions do %>
    #       <%= poetry_button(variant: :ghost) { "Auto" } %>
    #     <% end %>
    #     <% composer.with_send_actions do %>
    #       <%= poetry_button(variant: :ghost, size: :icon, label: "Microphone") { poetry_icon(name: :mic) } %>
    #     <% end %>
    #   <% end %>
    #
    # @example A reply running, and an error over the body
    #   <%= astryx_component_chat_composer(id: "composer", url: messages_path, status: :running,
    #                                      stop_url: stop_chat_path(chat), status_type: :error,
    #                                      status_message: "Failed to send message. Please try again.",
    #                                      status_position: :top) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_chat_composer

      DENSITIES = %i[compact balanced spacious].freeze
      ELEVATIONS = %i[none low].freeze
      STATUS_TYPES = %i[error warning].freeze
      STATUS_POSITIONS = %i[top bottom].freeze
      # The status bar's glyphs, by their Lucide names.
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert" }.freeze

      AGENT_RULES = [
        "status: (:idle, :running, :stopping) is Poetry's composer state: :running shows Stop, which posts to " \
        "stop_url:. Redraw it with poetry_composer_action(id:, status:) in a Turbo Stream replace of \"<id>-action\".",
        "status_type: (:error, :warning) and status_message: show the bar before (status_position: :top) or " \
        "after the body; it is a different thing from status:.",
        "Header actions are poetry_button(variant: :ghost, size: :\"icon-sm\", label:); footer and send actions " \
        "are ghost buttons at the default size, so they match Send's 32px. Buttons are type: :button.",
        "A mention or command menu is composer.with_menu(trigger:, label:) with menu.with_item, as on poetry_composer.",
        "with_drawer holds attachments or context chips over the body (the astryx-component-chat-composer-drawer item)."
      ].freeze

      renders_one :drawer, doc: "Content before the body: attachments, context chips."
      renders_one :header_actions, doc: "The header's start: small icon-only ghost buttons (mention, attach)."
      renders_one :header_context, doc: "The header's end: context such as a context-window meter or a line of text."
      renders_one :footer_actions, doc: "The footer's start: a model selector, settings. Wraps when narrow."
      renders_one :send_actions, doc: "Actions just before Send (a microphone)."

      use_stimulus do
        on :root do
          controller(:"community--astryx-component-chat-composer") { register }
        end
        on :body do
          controller(:"community--astryx-component-chat-composer") { target :body }
        end
      end

      style :density, default: :balanced, variants: DENSITIES,
                      doc: "compact tightens the body's padding to 8px and its gaps to 4px; balanced and spacious are 12px."
      style :elevation, default: :low, variants: ELEVATIONS,
                        doc: "low raises the body with a shadow that deepens on hover and focus; none is flat with a border."

      option :id, :string, required: true,
                           doc: "Poetry's composer's DOM id: the form is \"<id>-form\", the field \"<id>-input\", " \
                                "the Send/Stop slot \"<id>-action\"."
      option :url, :string, required: true, doc: "Where the message posts, the original's onSubmit."
      option :name, :string, default: "message", doc: "The param key the message text arrives under."
      option :value, :string, doc: "A draft to open with."
      option :placeholder, :string, doc: "The field's hint while it is empty; Type a message… by default."
      option :label, :string, doc: "The field's accessible name; Message input by default."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the composer and disables the field and Send; a Stop shown stays usable."
      option :status, :symbol, default: :idle,
                               doc: "Poetry's composer state: Send (:idle), Stop (:running), Stop busy (:stopping)."
      option :stop_url, :string, doc: "Where Stop posts, the original's onStop. Required for any status: but :idle."
      option :version, :integer, doc: "Stamped on the Send/Stop slot for a versioned replace."
      option :send_label, :string, doc: "Send's accessible name; Send by default."
      option :stop_label, :string, doc: "Stop's accessible name; Stop by default."
      option :dictation, :boolean, default: false,
                                   doc: "Shows Poetry's microphone beside Send, drawn by the dictation restyle; it writes what is said " \
                                        "into the field through the browser's speech recognition, and only where the browser has one."
      option :dictation_lang, :string,
             doc: "The language to listen for, as a BCP 47 tag (\"en-US\"). Defaults to the page's lang, then the browser's."
      option :dictate_label, :string, doc: "The microphone button's accessible name; Dictate by default."
      option :status_type, :symbol, doc: "Shows the status bar: :error or :warning."
      option :status_message, :string, doc: "The status bar's message."
      option :status_position, :symbol, default: :bottom, doc: "Where the status bar sits: :top or :bottom of the body."

      validates :status_type, inclusion: { in: STATUS_TYPES }, allow_nil: true
      validates :status_position, inclusion: { in: STATUS_POSITIONS }

      part "astryx-component-chat-composer", "The frame: the status bar, the drawer and the body, in a column; " \
                                             "publishes --astryx-chat-composer-radius for the drawer",
           states: {
             "data-density" => { condition: "always", values: DENSITIES.map(&:to_s) },
             "data-elevation" => { condition: "always", values: ELEVATIONS.map(&:to_s) },
             "data-disabled" => "disabled: true - the composer dims and takes no pointer"
           }
      part "astryx-component-chat-composer-body", "The rounded surface holding the header, the field and the footer",
           states: {
             "data-keyboard-focus" => "the field took focus from the keyboard (controller-set) - the body is ringed"
           }
      part "astryx-component-chat-composer-header", "The header row, rendered with header actions or context"
      part "astryx-component-chat-composer-header-start", "The header's actions"
      part "astryx-component-chat-composer-header-end", "The header's context, in small muted type"
      part "astryx-component-chat-composer-footer-start", "The footer's actions, wrapping, at the start of the footer"
      part "astryx-component-chat-composer-send-actions", "The actions just before Send"
      part "astryx-component-chat-composer-status", "The bar tucked behind the body; role=alert for an error",
           states: {
             "data-type" => { condition: "always", values: STATUS_TYPES.map(&:to_s) },
             "data-position" => { condition: "always", values: STATUS_POSITIONS.map(&:to_s) }
           }

      # Runs the block first, so its slots and menus are collected before
      # the template reads them.
      # @api private
      def before_render
        content
      end

      # Adds a menu that opens over the composer while the word at the
      # caret starts with its trigger, as poetry_composer's with_menu does;
      # its block adds the options with menu.with_item.
      #
      # @return [self]
      def with_menu(**options, &block)
        menus << [ options, block ]
        self
      end

      # The frame's attributes: its density, elevation and disabled state.
      def root_attributes
        attrs = { "data-density" => density, "data-elevation" => elevation }
        attrs["data-disabled"] = "" if disabled
        super(attrs)
      end

      private

      def menus = (@menus ||= [])

      def header? = header_actions? || header_context?
      def status_bar? = status_type.present?

      # Poetry's composer, with the original's defaults for the words.
      def composer
        Poetry::Ui::Composer::Component.new(
          id:, url:, name:, value:, disabled:, status:, stop_url:, version:,
          dictation:, dictation_lang:, dictate_label:,
          placeholder: placeholder || t("community.astryx_component_chat_composer.placeholder", default: "Type a message…"),
          label: label.presence || t("community.astryx_component_chat_composer.label", default: "Message input"),
          send_label: send_label.presence || t("community.astryx_component_chat_composer.send", default: "Send"),
          stop_label: stop_label.presence || t("community.astryx_component_chat_composer.stop", default: "Stop"),
          input_class: css(:input), class: css(:composer)
        )
      end

      # The bar behind the body: the status glyph and the message. An error
      # is an alert and a warning a status, so a bar that arrives with a
      # redraw is read out.
      def status_bar
        attrs = { "data-type" => status_type, "data-position" => status_position,
                  "role" => (status_type == :error ? "alert" : "status") }
        element_tag(:div, **element_attributes(:status, attrs)) do
          safe_join([ render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(status_type), class: css(:glyph))),
                      element_tag(:span, status_message.to_s) ])
        end
      end
    end
  end
end
