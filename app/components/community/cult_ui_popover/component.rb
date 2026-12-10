# frozen_string_literal: true

module Community
  module CultUiPopover
    # A button that grows into a panel over itself: pressing it, the
    # trigger's box grows into the panel (364 by 200 unless content_class:
    # says otherwise) and the trigger's words travel to the panel's
    # placeholder; Escape, a press outside, the close button and a submit
    # shrink it back. The block yields the popover and its parts: form
    # (posts the note to url:, closes the panel and clears the note),
    # label (the placeholder the words travel to, hidden once the note has
    # text), textarea (the note, focused on open), footer, close_button,
    # submit_button, and header, body and button for panels that hold
    # something else. The morph is the morphing popover item's; this one
    # adds the form's controller.
    #
    # Adapted from cult-ui's popover (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version shares its open state and note through a context provider;
    # here the root is the provider, with_trigger the trigger, and the
    # form's onSubmit callback is a url: the form posts to and a
    # community--cult-ui-popover:submit event carrying the note.
    #
    # @example Feedback that posts to the host
    #   <%= cult_ui_popover do |popover| %>
    #     <% popover.with_trigger { "Add Feedback" } %>
    #     <%= popover.form(url: feedback_path) do %>
    #       <%= popover.label { "Add Feedback" } %>
    #       <%= popover.textarea(name: "feedback[note]") %>
    #       <%= popover.footer do %>
    #         <%= popover.close_button %>
    #         <%= popover.submit_button %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    # @example A menu
    #   <%= cult_ui_popover(content_class: "h-48 w-48") do |popover| %>
    #     <% popover.with_trigger { "Quick Actions" } %>
    #     <%= popover.header { "Quick Actions" } %>
    #     <%= popover.body do %>
    #       <%= popover.button { safe_join([poetry_icon(name: :plus, class: "size-4"), tag.span("New File")]) } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_popover

      CONTROLLER = :"community--cult-ui-popover"
      MORPH = Community::MotionPrimitivesMorphingPopover::Component
      # The Button props close_button and submit_button pass through.
      BUTTON_PROPS = %i[variant size label type disabled].freeze

      AGENT_RULES = [
        "with_trigger { words } is the button that opens it (Button props: variant:, size:, class:); its words " \
        "travel to popover.label in the panel.",
        "content_class: sizes the panel (364 by 200 by default; h-48 w-48 for a small one).",
        "A note: popover.form(url:) holding popover.label, popover.textarea and popover.footer with " \
        "popover.close_button and popover.submit_button. A submit posts to url:, dispatches " \
        "community--cult-ui-popover:submit with the note, closes the panel and clears the note; without url: " \
        "the post is held back and the event is all it sends.",
        "Other panels: popover.header, popover.body and popover.button (a menu row; wire it with data: { action: })."
      ].freeze

      REQUIRED_SLOTS = { trigger: "the button that opens the popover" }.freeze
      SLOT_RENDERS = { trigger: Poetry::Ui::Button::Component }.freeze

      renders_one :trigger,
                  doc: "The words of the button that opens the popover (keywords are Button props); they travel to " \
                       "popover.label when the panel opens.",
                  renders: lambda { |**options, &block|
                    @trigger_options = options
                    block ? block.call : ""
                  }

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :clear, on: "#{MORPH::CONTROLLER}:close"
          end
        end
        on :form do
          controller(CONTROLLER) { action :submit, on: :submit }
          controller(MORPH::CONTROLLER) { action :close, on: :submit }
        end
        on :textarea do
          controller(CONTROLLER) { target :note }
        end
        on :close do
          controller(MORPH::CONTROLLER) { action :close, on: :click }
        end
      end

      option :content_class, :string,
             doc: "Classes merged onto the panel, such as its size (h-48 w-48); 364 by 200 when blank."

      requires_content "the popover's panel"

      part "cult-ui-popover", "The root, the morphing popover's: the trigger, and the panel centred over it"
      part "cult-ui-popover-form", "form: the note's form, filling the panel; it posts to url:"
      part "cult-ui-popover-textarea", "textarea: the note, bare, under the placeholder"
      part "cult-ui-popover-footer", "footer: the row under the note, close at the start and submit at the end"
      part "cult-ui-popover-header", "header: a panel's title"
      part "cult-ui-popover-body", "body: a panel's padded content"
      part "cult-ui-popover-button", "button: a menu row, an icon and its words"

      def before_render
        raise ArgumentError, "CultUiPopover requires with_trigger" unless trigger?

        ensure_content!
      end

      # The note's form: fills the panel, posts to url: and, on submit,
      # hands the note to community--cult-ui-popover:submit, closes the
      # panel and clears the note. Without url: the post is held back.
      #
      # @param url [String, nil] where the form posts; nil for the event alone
      # @param method [Symbol] the form's method
      # @param attributes [Hash] the form's own attributes (class, data)
      # @return [ActiveSupport::SafeBuffer] the form
      def form(url: nil, method: :post, **attributes, &block)
        inner = block ? helpers.capture(&block) : ""
        own = {}
        own["data-#{CONTROLLER}-post-param"] = "false" if url.blank?
        helpers.form_with(url: url.presence || "", method: method, html: part_attributes(:form, attributes, own)) { inner }
      end

      # The placeholder the trigger's words travel to: over the note, hidden
      # once it has text, and hidden from screen readers (the note is named
      # by it instead).
      #
      # @param text [String, nil] the words, or a block
      # @param attributes [Hash] the span's own attributes
      # @return [ActiveSupport::SafeBuffer] the placeholder
      def label(text = nil, **attributes, &block)
        words = block ? helpers.capture(&block) : text.to_s
        @placeholder = helpers.strip_tags(words.to_s).squish.presence
        own = { "aria-hidden" => "true" }.merge(morph.shared(:label))
        element_tag(:span, words, **part_attributes(:label, attributes, own, slot: false))
      end

      # The note: a bare field filling the panel, focused when it opens.
      #
      # @param name [String] the field's name in the post
      # @param label [String, nil] its accessible name; the placeholder's words when blank
      # @param attributes [Hash] the field's own attributes
      # @return [ActiveSupport::SafeBuffer] the textarea
      def textarea(name: "note", label: nil, **attributes)
        own = { "name" => name, "placeholder" => " ", "aria-label" => label.presence || @placeholder || "Note" }
        content_tag(:textarea, "", **part_attributes(:textarea, attributes, own))
      end

      # The row under the note.
      #
      # @return [ActiveSupport::SafeBuffer] the footer
      def footer(text = nil, **attributes, &block) = block_part(:footer, text, attributes, &block)

      # An X that closes the panel, named "Close popover".
      #
      # @param attributes [Hash] Button props and attributes
      # @return [ActiveSupport::SafeBuffer] the button
      def close_button(**attributes)
        icon = render(Poetry::Ui::Icon::Component.new(name: :x))
        composed_button(:close, { variant: :ghost, size: :"icon-sm", label: "Close popover" }, attributes, icon,
                        stimulus_attributes_for(:close))
      end

      # The form's submit button, "Submit" unless a block gives other words.
      #
      # @param attributes [Hash] Button props and attributes
      # @return [ActiveSupport::SafeBuffer] the button
      def submit_button(**attributes, &block)
        words = block ? helpers.capture(&block) : "Submit"
        composed_button(:submit, { type: :submit, variant: :outline, size: :sm }, attributes, words,
                        { "aria-label" => "Submit note" })
      end

      # A panel's title.
      #
      # @return [ActiveSupport::SafeBuffer] the header
      def header(text = nil, **attributes, &block) = block_part(:header, text, attributes, &block)

      # A panel's padded content.
      #
      # @return [ActiveSupport::SafeBuffer] the body
      def body(text = nil, **attributes, &block) = block_part(:body, text, attributes, &block)

      # A menu row: a full-width button for an icon and its words.
      #
      # @param attributes [Hash] the button's own attributes (data: { action: } wires it)
      # @return [ActiveSupport::SafeBuffer] the row
      def button(text = nil, **attributes, &block)
        words = block ? helpers.capture(&block) : text.to_s
        element_tag(:button, words, **part_attributes(:button, attributes, { "type" => "button" }))
      end

      private

      # The morphing popover this one renders as: its root wears this
      # component's slot, identity, classes and controller.
      def morph
        @morph ||= begin
          root = Poetry::Core::HTML::Attributes.merged({ "data-slot" => root_slot }, stimulus_attributes_for(:root),
                                                       html_attributes)
          MORPH.new(content_class: classnames(css(:panel), content_class), identity: self.class.component_title,
                    **root.symbolize_keys)
        end
      end

      def trigger_options = { variant: :outline }.merge(@trigger_options || {})

      # A Poetry Button for a part: its props, then the caller's attributes
      # over the part's own (wiring concatenated), the classes merged after
      # the dictionary's.
      def composed_button(part, props, attributes, inner, own)
        props = props.merge(attributes.slice(*BUTTON_PROPS))
        html = Poetry::Core::HTML::Attributes.merged(own, attributes.except(*BUTTON_PROPS))
        html["class"] = classnames(css(part), html["class"])
        render(Poetry::Ui::Button::Component.new(**props, **html.symbolize_keys)) { inner }
      end

      def block_part(part, text, attributes, &block)
        words = block ? helpers.capture(&block) : text.to_s
        element_tag(:div, words, **part_attributes(part, attributes))
      end

      # A part's attributes: its slot, wiring and classes, the caller's
      # classes merged after the dictionary's.
      def part_attributes(part, attributes, own = {}, slot: true)
        attributes = attributes.dup
        given = attributes.delete(:class) || attributes.delete("class")
        markup = own.merge("class" => classnames(css(part), given)).merge(attributes)
        slot ? element_attributes(part, markup) : element_attributes(markup)
      end
    end
  end
end
