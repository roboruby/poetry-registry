# frozen_string_literal: true

module Community
  module AstryxComponentTextInput
    # A field for short text: a name, an email, a search query. The label,
    # description, marks, label tooltip and status are the
    # astryx-component-field item's; the box is a 28, 32 or 36px row with an
    # optional start icon, the input, a spinner while loading, a clear
    # button while text is set, and the status glyph. type: is text,
    # password, email, search, tel or url and reaches the input unchanged.
    #
    # Every keystroke dispatches community--astryx-component-text-input:change
    # with { value }; Enter dispatches :enter, except while an input method
    # is composing; the clear button empties the input, dispatches :change
    # with "" and focuses it. A disabled field keeps its tab stop
    # (aria-disabled, read only), takes no key and posts nothing; with
    # disabled_message: a tooltip explains why, on hover and focus.
    #
    # labelled_by: renders the box alone, named by another element, with no
    # label, description or status of its own: the seat for a control that
    # composes this one.
    #
    # live_status: true is the field's status seam: the field and this box
    # render their status parts in <template>s (the box's glyph for each
    # status, and the hidden "Invalid value" for an error with no message),
    # and a host's script sets or clears the status by writing the field's
    # status and message values.
    #
    # input_attributes: is the seat for a host's attributes on the <input>
    # itself (a combobox's role and aria-*, inputmode, maxlength): they
    # join the port's own, which keep their values (OWN_INPUT_KEYS and any
    # attribute the port writes), while aria-describedby, class,
    # data-controller and data-action take the host's tokens after the
    # port's. Other keywords still land on the control's root.
    #
    # Adapted from Astryx's TextInput (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/TextInput/TextInput.tsx at v0.7.22, the field
    # surface from Field/inputStyles.stylex.ts and
    # Field/InputClearButton.tsx, the status glyph from
    # hooks/useInputStatusIcon.tsx, the busy announcement from
    # hooks/useBusyAnnouncement.ts.
    #
    # @example An email address with a start icon and a clear button
    #   <%= astryx_component_text_input(id: "email", name: "email", label: "Email", type: :email,
    #                                   placeholder: "you@example.com", start_icon: :mail, clear: true) %>
    #
    # @example A required username with a warning
    #   <%= astryx_component_text_input(id: "username", name: "username", label: "Username", value: "admin", required: true,
    #                                   status: :warning, status_message: "This username is reserved") %>
    #
    # @example A status a host's script sets on the field's root
    #   <%= astryx_component_text_input(id: "email", name: "email", label: "Email", live_status: true) %>
    #
    # @example A search box that is the combobox of a results list
    #   <%= astryx_component_text_input(id: "search", label: "Search settings", label_hidden: true, start_icon: :search,
    #                                   autocomplete: "off",
    #                                   input_attributes: { role: "combobox",
    #                                                       aria: { autocomplete: "list", controls: "results", expanded: "false" } }) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_text_input

      SIZES = %i[sm md lg].freeze
      TYPES = %i[text password email search tel url].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      FIELD = Community::AstryxComponentField::Component::CONTROLLER
      # The input's attributes the port owns: a host's value for one in
      # input_attributes: is dropped, as is one for any attribute the port
      # writes (data-slot, its controller's target, and placeholder,
      # autocomplete, spellcheck or autofocus when their option is set).
      OWN_INPUT_KEYS = %w[id name type value readonly disabled aria-disabled aria-invalid aria-required aria-busy
                          aria-labelledby].freeze
      # Token lists a host's input_attributes: join after the port's own.
      JOINED_INPUT_KEYS = %w[class data-controller data-action].freeze

      # The original's English, the default of each lookup.
      ENGLISH = {
        clear: "Clear %{label}", loading: "Loading", error_fallback: "Invalid value",
        error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "value: is the text at load; listen for community--astryx-component-text-input:change (detail { value }) to act on typing.",
        "type: is text, password, email, search, tel or url; width is a class on a wrapper (w-75), never an option.",
        "Attributes for the <input> itself (role: \"combobox\", aria-controls, inputmode) go in input_attributes:; " \
        "other keywords land on the control's root."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-text-input" do
            register
            value :disabled
            value :loading
            value :loading_text
          end
          controller(FIELD) { target :edge, if: :live_status? }
        end
        on(:status) { controller(FIELD) { target :glyph, if: :live_status? } }
        on(:glyph_template) { controller(FIELD) { target :glyph_template } }
        on(:fallback_template) { controller(FIELD) { target :status_template } }
        on :box do
          controller :"community--astryx-component-text-input" do
            target :box
            action :press, on: :click
            action :reveal, on: :focusin, if: :disabled_message?
            action :conceal, on: :focusout, if: :disabled_message?
          end
        end
        on :input do
          controller :"community--astryx-component-text-input" do
            target :input
            action :typed, on: :input
            action :keydown, on: :keydown
          end
        end
        on :clear do
          controller :"community--astryx-component-text-input" do
            target :clear
            action :hold, on: :pointerdown
            action :clear, on: :click
          end
        end
        on :announcement do
          controller(:"community--astryx-component-text-input") { target :announcement }
        end
      end

      option :id, :string, doc: "The input's DOM id: the label's for, and the start of every other id the field renders."
      option :label, :string, required: true,
                              doc: "The field's label, always rendered for assistive technology (with labelled_by:, only in the clear button's name)."
      option :labelled_by, :string,
             doc: "The id of the element that names the input: the box renders alone, with no label, description or status."
      option :described_by, :string, doc: "More ids that describe the input, after the field's own."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the field."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required on the input."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :name, :string, doc: "The form param the text posts under; absent while disabled."
      option :value, :string, doc: "The text at load."
      option :placeholder, :string, doc: "The input's placeholder while empty."
      option :type, :symbol, default: :text, doc: "The input's type: text, password, email, search, tel or url."
      option :start_icon, :symbol, format: :"icon-name", doc: "An icon at the start of the box, by its Lucide name."
      option :clear, :boolean, default: false, doc: "Shows a clear button at the field's end while text is set."
      option :loading, :boolean, default: false, doc: "Shows a spinner at the field's end, marks the input busy and announces it."
      option :size, :symbol, default: :md, doc: "The field's height: sm 28px, md 32px, lg 36px."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field, which keeps its tab stop and reads only; the text does not post."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the field and the input's description."
      option :readonly, :boolean, default: false, doc: "Shows the text at full strength and posts it, but nothing edits it."
      option :autofocus, :boolean, default: false, doc: "Focuses the input when the page loads."
      option :autocomplete, :string, doc: "The input's autocomplete attribute."
      option :spellcheck, :boolean, doc: "Sets the input's spellcheck attribute; unset, the browser decides."
      option :status, :symbol, doc: "error, warning or success: the field's edge and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the field with a glyph inside it; detached " \
                                            "floats it below; tooltip shows only the glyph, a button that shows the message."
      option :live_status, :boolean, default: false,
                                     doc: "The status can change in the browser: a host's script writes the field's status and " \
                                          "message values (astryx-component-field's live_status:); not with labelled_by:."
      option :input_attributes, ActiveModel::Type::Value.new,
             doc: "HTML attributes for the <input> itself (a role, aria-*, inputmode, data-*), joined to the port's own: " \
                  "its id, name, type, value, readonly and aria-disabled, -invalid, -required, -busy and -labelledby win, " \
                  "aria-describedby takes these ids after its own, class, data-controller and data-action join."

      validates :size, inclusion: { in: SIZES }
      validates :type, inclusion: { in: TYPES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }

      part "astryx-component-text-input", "The control: the field box and its announcement, inside the field's column",
           states: {
             "data-size" => { condition: "always - the field's height", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-readonly" => "set when readonly: is",
             "data-loading" => "set when loading: is",
             "data-has-value" => "text is set (the controller flips it)"
           }
      part "astryx-component-text-input-box", "The bordered field: the icon, the input, the spinner, the clear button and the glyph"
      part "astryx-component-text-input-icon", "The start icon"
      part "astryx-component-text-input-input", "The text input, wearing input_attributes:"
      part "astryx-component-text-input-spinner", "The busy spinner while loading:"
      part "astryx-component-text-input-clear", "The clear button, shown while text is set"
      part "astryx-component-text-input-status", "The status glyph (a button with the tooltip variant)"
      part "astryx-component-text-input-error-message", "An error with no message: the words for assistive technology only"
      part "astryx-component-text-input-announcement", "The polite region that announces a busy start"
      part "astryx-component-text-input-glyph-template", "With live_status: the status glyph of one status, which the field's " \
                                                         "controller stamps in the glyph's place",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) },
                     "data-plain" => "the tooltip variant's glyph for a status with no message" }
      part "astryx-component-text-input-fallback-template", "With live_status: the hidden words of an error with no message"

      # The field round the control, or the control alone with labelled_by:.
      # @api private
      def call
        return control if lone?

        render(field) { control }
      end

      # The control's attributes: its size, status and states, beside the
      # host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-readonly"] = "" if readonly && !disabled
        attrs["data-loading"] = "" if loading
        attrs["data-has-value"] = "" if value.present?
        super(attrs.compact)
      end

      # The input's id.
      def input_id = @input_id ||= id.presence || poetry_instance_id("astryx-component-text-input")

      # The words announced when the field turns busy.
      # @api private
      def loading_text = say(:loading)

      # Whether the disabled field explains itself in a tooltip.
      # @api private
      def disabled_message? = disabled && disabled_message.present?

      # Whether the field's status seam is on: never for the box alone.
      # @api private
      def live_status? = live_status && !lone?

      private

      def lone? = labelled_by.present?

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id: input_id, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant:, live_status: live_status?
        )
      end

      def control
        parts = [ disabled_message? ? tooltip_box : box, error_message, fallback_template, announcement, disabled_reason ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # The box: the icon, the input, the spinner, the clear button and the
      # status glyph, 8px apart; with live_status: each status's glyph in a
      # template behind them.
      def box(extra = {})
        glyph = status_glyph(status, status_message) if status
        inner = safe_join([ icon, input_tag, spinner, clear_button, glyph, *glyph_templates ].compact)
        element_tag(:div, inner, **Poetry::Core::HTML::Attributes.merged(element_attributes(:box), extra).symbolize_keys)
      end

      # A disabled field with a reason: the box is the trigger of Poetry's
      # tooltip, above it, and the controller hands it the focus of the
      # input inside.
      def tooltip_box
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(compose: true) { |wiring| box(trigger_wiring(wiring)) }
          disabled_message
        end
      end

      def trigger_wiring(wiring)
        data = wiring.fetch(:data, {}).transform_keys { "data-#{it.to_s.dasherize}" }
        { "id" => wiring[:id] }.merge(data)
      end

      def icon
        return unless start_icon

        element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: start_icon)),
                    **element_attributes(:icon, { "aria-hidden" => "true" }))
      end

      def input_tag
        attrs = {
          "type" => type.to_s, "value" => value, "placeholder" => placeholder, "autocomplete" => autocomplete,
          "spellcheck" => (spellcheck.to_s unless spellcheck.nil?), "autofocus" => (true if autofocus),
          "name" => (name unless disabled), "aria-busy" => (true if loading)
        }
        attrs["readonly"] = true if disabled || readonly
        attrs["aria-disabled"] = "true" if disabled
        attrs.merge!(control_attributes)
        element_tag(:input, **joined_input_attributes(element_attributes(:input, attrs.compact)).symbolize_keys)
      end

      # The host's input_attributes: joined to the port's own: a key the
      # port owns or writes keeps its value, aria-describedby takes the
      # host's ids after the port's, and class, data-controller and
      # data-action join after the port's own wiring.
      def joined_input_attributes(own)
        host = Poetry::Core::HTML::Attributes.merged(input_attributes.presence || {})
        return own if host.empty?

        described = [ own["aria-describedby"], host["aria-describedby"] ].join(" ").split.uniq.join(" ").presence
        added = host.reject do |key, _|
          key == "aria-describedby" || OWN_INPUT_KEYS.include?(key) || (own.key?(key) && JOINED_INPUT_KEYS.exclude?(key))
        end
        Poetry::Core::HTML::Attributes.merged(own, added).merge("aria-describedby" => described).compact
      end

      # The id, the description and aria-invalid and aria-required: the
      # field's, or, alone, the box's own.
      def control_attributes
        attrs = lone? ? { "id" => input_id, "aria-labelledby" => labelled_by } : field.control_attributes.dup
        attrs["aria-invalid"] = true if lone? && error?
        attrs["aria-required"] = true if lone? && required && !optional
        attrs["aria-describedby"] = described_by_ids.presence
        attrs
      end

      def described_by_ids
        own = lone? ? nil : field.control_attributes["aria-describedby"]
        [ own, described_by, ("#{input_id}-status" if bare_error?),
          ("#{input_id}-disabled-reason" if disabled_message?) ].compact_blank.join(" ")
      end

      def error? = status&.to_sym == :error

      # An error with no message: the field has no status box, so a hidden
      # text says what the glyph shows.
      def bare_error? = error? && status_message.blank? && !lone?

      def error_message
        return unless bare_error?

        fallback_words
      end

      def fallback_words
        element_tag(:span, say(:error_fallback), **element_attributes(:error_message, { "id" => "#{input_id}-status" }))
      end

      # With live_status: the hidden words of an error with no message, for
      # the field's controller to stamp.
      def fallback_template
        return unless live_status?

        element_tag(:template, fallback_words, **element_attributes(:fallback_template, { "data-status" => "fallback" }))
      end

      # The busy spinner: decorative, the announcement speaks for it.
      def spinner
        return unless loading

        element_tag(:span, render(Community::AstryxComponentSpinner::Component.new(size: :sm)),
                    **element_attributes(:spinner, { "aria-hidden" => "true" }))
      end

      def announcement
        element_tag(:span, "", **element_attributes(:announcement, { "role" => "status" }))
      end

      def clear_button
        return if disabled || readonly || !clear

        attrs = element_attributes(:clear, { "type" => "button" }).symbolize_keys
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-xs", label: say(:clear, label:), **attrs)) do
          render(Poetry::Ui::Icon::Component.new(name: :x))
        end
      end

      # The status glyph inside the field: plain beside an attached message,
      # a button that shows the message for the tooltip variant, none for a
      # detached one.
      def status_glyph(type, message)
        return if status_variant.to_sym == :detached

        glyph = render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(type.to_sym)))
        if status_variant.to_sym == :tooltip && message.present?
          return element_tag(:span, status_tip(type, glyph, message), **element_attributes(:status, { "data-status" => type.to_s }))
        end

        element_tag(:span, glyph, **element_attributes(:status, { "data-status" => type.to_s, "aria-hidden" => "true" }))
      end

      def status_tip(type, glyph, message)
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, content_class: "astryx-component-tooltip")) do |tip|
          tip.with_trigger(variant: :ghost, size: :"icon-xs", label: say(type.to_sym)) { glyph }
          message
        end
      end

      # With live_status: each status's glyph in a template, for the field's
      # controller to stamp. The tooltip variant's glyph is a button whose
      # tooltip takes the message the controller writes in; beside it, the
      # plain glyph for a status with no message.
      def glyph_templates
        return [] unless live_status? && status_variant.to_sym != :detached

        STATUSES.flat_map do |type|
          if status_variant.to_sym == :tooltip
            words = element_tag(:span, type.to_s, "data-astryx-component-field-message" => "")
            [ glyph_template(type, status_glyph(type, words)), glyph_template(type, status_glyph(type, nil), plain: true) ]
          else
            [ glyph_template(type, status_glyph(type, nil)) ]
          end
        end
      end

      def glyph_template(type, glyph, plain: false)
        attrs = { "data-status" => type.to_s, "data-plain" => ("" if plain) }.compact
        element_tag(:template, glyph, **element_attributes(:glyph_template, attrs))
      end

      def disabled_reason
        return unless disabled_message?

        content_tag(:span, disabled_message, id: "#{input_id}-disabled-reason", hidden: true)
      end

      def say(key, **values)
        t("community.astryx_component_text_input.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
