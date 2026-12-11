# frozen_string_literal: true

module Community
  module CultUiFloatingPanel
    # A button that opens a floating panel just under itself. Pressing it,
    # the page behind blurs, the panel rises in at the trigger's left edge,
    # 8 px below it, and the trigger's words travel down into the panel's
    # title row while its header, body and footer fade in one after
    # another. Escape, a press outside, the close button and a submit close
    # it: the panel sinks back, the blur clears and the title travels back
    # into the trigger. The panel is a modal dialog named by its title;
    # focus goes to its note field (or the panel) when it opens and back to
    # the trigger when it closes, and every close clears the note.
    #
    # The block yields the panel and its parts: form (posts the note to
    # url:, dispatches community--cult-ui-floating-panel:submit with it and
    # closes the panel), label (hidden while the note has text), textarea
    # (the note, focused on open), header, body, footer, close_button,
    # submit_button and button (a full-width row; stagger: n enters it n
    # tenths of a second after the panel opens).
    #
    # Adapted from cult-ui's floating-panel (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version shares its open state, note and title through a context
    # provider and moves the trigger's words with a shared layoutId; here
    # the root is the provider, with_trigger the trigger, title: the
    # trigger's title prop, and the form's onSubmit callback is a url: the
    # form posts to and a submit event carrying the note.
    #
    # @example A note that posts to the host
    #   <%= cult_ui_floating_panel(content_class: "w-80") do |panel| %>
    #     <% panel.with_trigger(variant: :default) { "Add Note" } %>
    #     <%= panel.form(url: notes_path) do %>
    #       <%= panel.body do %>
    #         <%= panel.label { "Note" } %>
    #         <%= panel.textarea(name: "note[body]", class: "min-h-[100px]") %>
    #       <% end %>
    #       <%= panel.footer do %>
    #         <%= panel.close_button %>
    #         <%= panel.submit_button %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    # @example Rows that enter one after another
    #   <%= cult_ui_floating_panel(content_class: "w-56") do |panel| %>
    #     <% panel.with_trigger(variant: :secondary) { "Quick Actions" } %>
    #     <%= panel.body do %>
    #       <%= panel.button(stagger: 0) { safe_join([poetry_icon(name: :plus, class: "size-4"), tag.span("New File")]) } %>
    #       <%= panel.button(stagger: 1) { safe_join([poetry_icon(name: :image, class: "size-4"), tag.span("Upload Image")]) } %>
    #     <% end %>
    #     <%= panel.footer { panel.close_button } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_floating_panel

      CONTROLLER = :"community--cult-ui-floating-panel"
      # The Button props with_trigger, close_button and submit_button pass through.
      BUTTON_PROPS = %i[variant size label type disabled].freeze
      # The rows' entrance steps, tenths of a second after the panel opens.
      STAGGER = (0..9)

      AGENT_RULES = [
        "with_trigger { words } is the button that opens the panel (Button props: variant:, size:, class:); " \
        "its words travel into the panel's title row (title: when it should read otherwise).",
        "content_class: sizes the panel (w-80, w-64, w-56).",
        "A note: panel.form(url:) holding panel.body with panel.label and panel.textarea, and panel.footer " \
        "with panel.close_button and panel.submit_button. A submit dispatches " \
        "community--cult-ui-floating-panel:submit with the note, posts to url: (held back without one), " \
        "closes the panel and clears the note.",
        "Other panels: panel.header, panel.body, panel.footer and panel.button (a full-width row; " \
        "stagger: 0 to 9 enters it that many tenths of a second after the panel opens)."
      ].freeze

      REQUIRED_SLOTS = { trigger: "the button that opens the panel" }.freeze
      SLOT_RENDERS = { trigger: Poetry::Ui::Button::Component }.freeze

      renders_one :trigger,
                  doc: "The words of the button that opens the panel (keywords are Button props, :outline by " \
                       "default); they travel into the panel's title row when it opens.",
                  renders: lambda { |**options, &block|
                    @trigger_options = options
                    block ? block.call : ""
                  }

      use_stimulus do
        on :root do
          controller(CONTROLLER) { register }
        end
        on :control do
          controller CONTROLLER do
            target :trigger
            action :open, on: :click
          end
        end
        on :trigger_label do
          controller(CONTROLLER) { target :label }
        end
        on :dialog do
          controller(CONTROLLER) { target :dialog }
        end
        on :layer do
          controller(CONTROLLER) { target :layer }
        end
        on :content do
          controller(CONTROLLER) { target :content }
        end
        on :title do
          controller(CONTROLLER) { target :title }
        end
        on :form do
          controller(CONTROLLER) { action :submit, on: :submit }
        end
        on :textarea do
          controller(CONTROLLER) { target :note }
        end
        on :close do
          controller(CONTROLLER) { action :close, on: :click }
        end
      end

      option :title, :string, doc: "The panel's title, in its top row and naming the dialog; the trigger's words " \
                                   "when blank."
      option :content_class, :string, doc: "Classes merged onto the panel, such as its width (w-80, w-64, w-56)."

      requires_content "the panel's parts"

      part "cult-ui-floating-panel", "The root: the trigger and the panel's dialog",
           states: { "data-open" => "open", "data-closed" => "closed or closing" }
      part "cult-ui-floating-panel-trigger", "Holds the trigger; grows on hover and shrinks on a press"
      part "cult-ui-floating-panel-trigger-label", "The trigger's words; they travel to the title and back"
      part "cult-ui-floating-panel-dialog", "The modal <dialog> filling the window, named by the title",
           states: { "data-open" => "open", "data-closed" => "closed or closing" }
      part "cult-ui-floating-panel-layer", "The layer that blurs the page behind the panel",
           states: { "data-open" => "blurring", "data-closed" => "clear or clearing" }
      part "cult-ui-floating-panel-content", "The panel, placed under the trigger's left edge"
      part "cult-ui-floating-panel-heading", "The panel's title row"
      part "cult-ui-floating-panel-title", "The title; it travels in from the trigger"
      part "cult-ui-floating-panel-form", "form: the note's form; it posts to url:"
      part "cult-ui-floating-panel-label", "label: the note's label, hidden while the note has text"
      part "cult-ui-floating-panel-textarea", "textarea: the note, bare, focused when the panel opens"
      part "cult-ui-floating-panel-header", "header: a heading that fades in and drops 10 px into place"
      part "cult-ui-floating-panel-body", "body: padded content that fades in and rises 10 px"
      part "cult-ui-floating-panel-footer", "footer: a row that fades in and rises 10 px, last"
      part "cult-ui-floating-panel-button", "button: a full-width row; with stagger: it enters on its own"

      def before_render
        raise ArgumentError, "CultUiFloatingPanel requires with_trigger" unless trigger?

        ensure_content!
      end

      def root_attributes = super({ "data-closed" => "" })

      # The note's form: posts to url: and, on submit, hands the note to
      # community--cult-ui-floating-panel:submit and closes the panel.
      # Without url: the post is held back and the event is all it sends.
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

      # The note's label: names the note field and hides while it has text.
      #
      # @param text [String, nil] the words, or a block
      # @param attributes [Hash] the label's own attributes; for: names another field
      # @return [ActiveSupport::SafeBuffer] the label
      def label(text = nil, **attributes, &block)
        words = block ? helpers.capture(&block) : text.to_s
        element_tag(:label, words, **part_attributes(:label, attributes, { "for" => note_id }))
      end

      # The note: a bare field, focused when the panel opens and cleared
      # when it closes.
      #
      # @param name [String] the field's name in the post
      # @param attributes [Hash] the field's own attributes
      # @return [ActiveSupport::SafeBuffer] the textarea
      def textarea(name: "note", **attributes)
        own = { "id" => note_id, "name" => name, "placeholder" => " " }
        element_tag(:textarea, "", **part_attributes(:textarea, attributes, own))
      end

      # A heading under the title row; it fades in and drops into place.
      #
      # @return [ActiveSupport::SafeBuffer] the header
      def header(text = nil, **attributes, &block) = block_part(:header, text, attributes, &block)

      # The panel's padded content; it fades in and rises into place.
      #
      # @return [ActiveSupport::SafeBuffer] the body
      def body(text = nil, **attributes, &block) = block_part(:body, text, attributes, &block)

      # The bottom row: the close button at its start; it fades in last.
      #
      # @return [ActiveSupport::SafeBuffer] the footer
      def footer(text = nil, **attributes, &block) = block_part(:footer, text, attributes, &block)

      # An arrow that closes the panel, named "Close floating panel".
      #
      # @param attributes [Hash] Button props and attributes
      # @return [ActiveSupport::SafeBuffer] the button
      def close_button(**attributes)
        icon = render(Poetry::Ui::Icon::Component.new(name: :"arrow-left"))
        composed_button(:close, { variant: :ghost, size: :"icon-sm", label: "Close floating panel" }, attributes,
                        icon, stimulus_attributes_for(:close))
      end

      # The form's submit button, "Submit Note" unless a block gives other words.
      #
      # @param attributes [Hash] Button props and attributes
      # @return [ActiveSupport::SafeBuffer] the button
      def submit_button(**attributes, &block)
        words = block ? helpers.capture(&block) : "Submit Note"
        composed_button(:submit, { type: :submit, variant: :outline, size: :sm }, attributes, words, {})
      end

      # A full-width row: an icon and its words, or any action. Wire it with
      # data: { action: }.
      #
      # @param stagger [Integer, nil] 0 to 9: the row fades in and drops 10 px
      #   into place that many tenths of a second after the panel opens
      # @param attributes [Hash] the button's own attributes
      # @return [ActiveSupport::SafeBuffer] the row
      def button(text = nil, stagger: nil, **attributes, &block)
        words = block ? helpers.capture(&block) : text.to_s
        own = { "type" => "button" }
        unless stagger.nil?
          raise ArgumentError, "stagger: takes 0 to 9, not #{stagger.inspect}" unless STAGGER.include?(stagger)

          own["data-stagger"] = stagger.to_s
        end
        element_tag(:button, words, **part_attributes(:button, attributes, own))
      end

      private

      def instance_id = @instance_id ||= poetry_instance_id("cult-ui-floating-panel")
      def dialog_id = "#{instance_id}-dialog"
      def title_id = "#{instance_id}-title"
      def note_id = "#{instance_id}-note"

      def title_text = title.presence || helpers.strip_tags(trigger.to_s).squish

      # The trigger: a Poetry Button wired to open the panel, its words in a
      # label that travels.
      def trigger_button
        options = { variant: :outline }.merge(@trigger_options || {})
        words = element_tag(:span, trigger.to_s, **element_attributes(:trigger_label))
        wiring = { "id" => "#{instance_id}-trigger", "aria-haspopup" => "dialog", "aria-expanded" => "false",
                   "aria-controls" => dialog_id }
        composed_button(:control, options.slice(*BUTTON_PROPS), options.except(*BUTTON_PROPS), words,
                        Poetry::Core::HTML::Attributes.merged(wiring, stimulus_attributes_for(:control)))
      end

      def dialog_attributes
        element_attributes(:dialog, { "id" => dialog_id, "aria-labelledby" => title_id, "data-closed" => "" })
      end

      def layer_attributes = element_attributes(:layer, { "data-closed" => "" })

      def content_attributes
        element_attributes(:content, { "tabindex" => "-1", "class" => classnames(css(:content), content_class) })
      end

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
      def part_attributes(part, attributes, own = {})
        attributes = attributes.transform_keys(&:to_s)
        given = attributes.delete("class")
        element_attributes(part, own.merge("class" => classnames(css(part), given)).merge(attributes))
      end
    end
  end
end
