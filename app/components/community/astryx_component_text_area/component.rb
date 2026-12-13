# frozen_string_literal: true

module Community
  module AstryxComponentTextArea
    # A field for longer text: comments, descriptions, messages. The label,
    # description, marks, label tooltip and status are the
    # astryx-component-field item's; the box is a bordered <textarea> of
    # rows: lines with an optional start icon, a spinner while loading, the
    # status glyph and, with max_length:, a character counter, all laid over
    # the textarea.
    #
    # max_length: is a soft limit: text past it is allowed, the counter
    # ("12/280", counted in user-perceived characters) takes the error
    # colour with a warning mark and the textarea is marked invalid.
    # Crossing into the last fifth of the limit announces the characters
    # remaining, politely; crossing the limit announces the characters over
    # it, at once. html_max_length: is the native maxlength.
    #
    # Every keystroke dispatches community--astryx-component-text-area:change
    # with { value }; Enter inserts a line and dispatches nothing. A disabled
    # field keeps its tab stop (aria-disabled, read only), takes no key and
    # posts nothing; with disabled_message: a tooltip explains why, on hover
    # and focus.
    #
    # labelled_by: renders the box alone, named by another element, with no
    # label, description or status of its own: the seat for a control that
    # composes this one.
    #
    # live_status: true is the field's status seam: the field and this box
    # render their status parts in <template>s (the box's glyph for each
    # status, and the hidden "Invalid value" for an error with no message),
    # and a host's script sets or clears the status by writing the field's
    # status and message values. Past the limit the textarea stays invalid
    # whatever status the host writes.
    #
    # Adapted from Astryx's TextArea (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/TextArea/TextArea.tsx at v0.7.22, the field surface
    # from Field/inputStyles.stylex.ts, the status glyph from
    # hooks/useInputStatusIcon.tsx, the busy announcement from
    # hooks/useBusyAnnouncement.ts, the count from utils/characters.ts.
    #
    # @example A status update with a counter
    #   <%= astryx_component_text_area(id: "update", name: "update", label: "Status update",
    #                                  placeholder: "What's on your mind?", max_length: 280) %>
    #
    # @example A required description with an error
    #   <%= astryx_component_text_area(id: "details", name: "details", label: "Details", value: "Fix the", required: true,
    #                                  status: :error, status_message: "Description must be at least 20 characters.") %>
    #
    # @example A status a host's script sets on the field's root
    #   <%= astryx_component_text_area(id: "bio", name: "bio", label: "Bio", max_length: 160, live_status: true) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_text_area

      SIZES = %i[sm md lg].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      FIELD = Community::AstryxComponentField::Component::CONTROLLER

      # The original's English, the default of each lookup. {count} and
      # {limit} are filled in the browser as the text changes.
      ENGLISH = {
        counter: "{count}/{limit}",
        remaining_one: "{count} character remaining", remaining_other: "{count} characters remaining",
        over_one: "{count} character over the limit", over_other: "{count} characters over the limit",
        loading: "Loading", error_fallback: "Invalid value",
        error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "value: is the text at load; listen for community--astryx-component-text-area:change (detail { value }) to act on typing.",
        "max_length: is a soft counter, never a cut; html_max_length: is the native maxlength. Width is a class on a wrapper (w-100), never an option."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-text-area" do
            register
            value :disabled
            value :readonly
            value :loading
            value :loading_text
            value :limit
            value :counter_format
            value :remaining_one
            value :remaining_other
            value :over_one
            value :over_other
          end
          controller(FIELD) { target :edge, if: :live_status? }
        end
        on(:status) { controller(FIELD) { target :glyph, if: :live_status? } }
        on(:glyph_template) { controller(FIELD) { target :glyph_template } }
        on(:fallback_template) { controller(FIELD) { target :status_template } }
        on :box do
          controller :"community--astryx-component-text-area" do
            target :box
            action :reveal, on: :focusin, if: :disabled_message?
            action :conceal, on: :focusout, if: :disabled_message?
          end
        end
        on :input do
          controller :"community--astryx-component-text-area" do
            target :input
            action :typed, on: :input
            action :keydown, on: :keydown
          end
        end
        on :counter do
          controller(:"community--astryx-component-text-area") { target :counter }
        end
        on :counter_value do
          controller(:"community--astryx-component-text-area") { target :counter_value }
        end
        on :announcement do
          controller(:"community--astryx-component-text-area") { target :announcement }
        end
        on :alert do
          controller(:"community--astryx-component-text-area") { target :alert }
        end
      end

      option :id, :string, doc: "The textarea's DOM id: the label's for, and the start of every other id the field renders."
      option :label, :string, required: true,
                              doc: "The field's label, always rendered for assistive technology."
      option :labelled_by, :string,
             doc: "The id of the element that names the textarea: the box renders alone, with no label, description or status."
      option :described_by, :string, doc: "More ids that describe the textarea, after the field's own."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the field."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required on the textarea."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :name, :string, doc: "The form param the text posts under; absent while disabled."
      option :value, :string, doc: "The text at load."
      option :placeholder, :string, doc: "The textarea's placeholder while empty."
      option :rows, :integer, default: 3, doc: "The visible lines; the height comes from them, not from size:."
      option :max_length, :integer,
             doc: "A soft limit in user-perceived characters: shows a counter, and past it the counter and textarea turn to the error look."
      option :html_max_length, :integer, doc: "The native maxlength, in UTF-16 code units: the browser stops typing there."
      option :start_icon, :symbol, format: :"icon-name", doc: "An icon at the start of the box, by its Lucide name."
      option :loading, :boolean, default: false, doc: "Shows a spinner at the field's end, marks the textarea busy and announces it."
      option :size, :symbol, default: :md, doc: "The inner padding: lg adds block padding; the height is rows:'s."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field, which keeps its tab stop and reads only; the text does not post."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the field and the textarea's description."
      option :readonly, :boolean, default: false, doc: "Shows the text at full strength and posts it, but nothing edits it."
      option :autofocus, :boolean, default: false, doc: "Focuses the textarea when the page loads."
      option :autocomplete, :string, doc: "The textarea's autocomplete attribute."
      option :spellcheck, :boolean, doc: "Sets the textarea's spellcheck attribute; unset, the browser decides."
      option :status, :symbol, doc: "error, warning or success: the field's edge and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the field with a glyph inside it; detached " \
                                            "floats it below; tooltip shows only the glyph, a button that shows the message."
      option :live_status, :boolean, default: false,
                                     doc: "The status can change in the browser: a host's script writes the field's status and " \
                                          "message values (astryx-component-field's live_status:); not with labelled_by:."

      validates :size, inclusion: { in: SIZES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }

      part "astryx-component-text-area", "The control: the field box and its announcements, inside the field's column",
           states: {
             "data-size" => { condition: "always - the inner padding", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-readonly" => "set when readonly: is",
             "data-loading" => "set when loading: is"
           }
      part "astryx-component-text-area-box", "The bordered field: the icon, the textarea, the end slot and the counter",
           states: { "data-start-icon" => "set with a start icon", "data-counter" => "set with max_length:" }
      part "astryx-component-text-area-icon", "The start icon"
      part "astryx-component-text-area-input", "The textarea"
      part "astryx-component-text-area-end-slot", "The spinner and the status glyph, over the box's top end; the textarea " \
                                                  "keeps room for what it shows"
      part "astryx-component-text-area-spinner", "The busy spinner while loading:"
      part "astryx-component-text-area-status", "The status glyph (a button with the tooltip variant)"
      part "astryx-component-text-area-counter", "The character count over the box's bottom end; data-over past the limit"
      part "astryx-component-text-area-counter-icon", "The warning mark shown past the limit"
      part "astryx-component-text-area-counter-value", "The count's text"
      part "astryx-component-text-area-error-message", "An error with no message: the words for assistive technology only"
      part "astryx-component-text-area-announcement", "The polite region for a busy start and the characters remaining"
      part "astryx-component-text-area-alert", "The assertive region for the characters over the limit"
      part "astryx-component-text-area-glyph-template", "With live_status: the status glyph of one status, which the field's " \
                                                        "controller stamps in the glyph's place",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) },
                     "data-plain" => "the tooltip variant's glyph for a status with no message" }
      part "astryx-component-text-area-fallback-template", "With live_status: the hidden words of an error with no message"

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
        super(attrs.compact)
      end

      # The textarea's id.
      def input_id = @input_id ||= id.presence || poetry_instance_id("astryx-component-text-area")

      # The words announced when the field turns busy.
      # @api private
      def loading_text = say(:loading)

      # The soft limit, for the controller; unset without max_length:.
      # @api private
      def limit = max_length

      # The counter's words, for the controller.
      # @api private
      def counter_format = say(:counter)

      # @api private
      def remaining_one = say(:remaining_one)

      # @api private
      def remaining_other = say(:remaining_other)

      # @api private
      def over_one = say(:over_one)

      # @api private
      def over_other = say(:over_other)

      # Whether the disabled field explains itself in a tooltip.
      # @api private
      def disabled_message? = disabled && disabled_message.present?

      # Whether the field's status seam is on: never for the box alone.
      # @api private
      def live_status? = live_status && !lone?

      private

      def lone? = labelled_by.present?

      def counter? = !max_length.nil?

      # The text the element holds; the parser drops a first newline, so one
      # that is the text's own is written twice.
      def textarea_text = value.to_s.start_with?("\n") ? "\n#{value}" : value.to_s

      def count = @count ||= value.to_s.scan(/\X/).length

      def over? = counter? && count > max_length

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id: input_id, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant:, live_status: live_status?
        )
      end

      def control
        parts = [ disabled_message? ? tooltip_box : box, error_message, fallback_template, announcement, alert, disabled_reason ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # The box: the textarea with the icon, the end slot and the counter
      # laid over it.
      def box(extra = {})
        inner = safe_join([ icon, input_tag, end_slot, counter ].compact)
        attrs = { "data-start-icon" => (true if start_icon), "data-counter" => (true if counter?) }.compact
        element_tag(:div, inner, **Poetry::Core::HTML::Attributes.merged(element_attributes(:box, attrs), extra).symbolize_keys)
      end

      # A disabled field with a reason: the box is the trigger of Poetry's
      # tooltip, above it, and the controller hands it the focus of the
      # textarea inside.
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
          "name" => (name unless disabled), "placeholder" => placeholder, "rows" => rows, "maxlength" => html_max_length,
          "autocomplete" => autocomplete, "spellcheck" => (spellcheck.to_s unless spellcheck.nil?),
          "autofocus" => (true if autofocus), "aria-busy" => (true if loading)
        }
        attrs["readonly"] = true if disabled || readonly
        attrs["aria-disabled"] = "true" if disabled
        attrs.merge!(control_attributes)
        element_tag(:textarea, textarea_text, **element_attributes(:input, attrs.compact))
      end

      # The id, the description and aria-invalid and aria-required: the
      # field's, or, alone, the box's own.
      def control_attributes
        attrs = lone? ? { "id" => input_id, "aria-labelledby" => labelled_by } : field.control_attributes.dup
        attrs["aria-invalid"] = true if (lone? && error?) || over?
        attrs["aria-required"] = true if lone? && required && !optional
        attrs["aria-describedby"] = described_by_ids.presence
        attrs
      end

      def described_by_ids
        own = lone? ? nil : field.control_attributes["aria-describedby"]
        [ own, described_by, ("#{input_id}-status" if bare_error?), ("#{input_id}-counter" if counter?),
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

      # The spinner and the status glyph, over the box's top end; with
      # live_status: each status's glyph in a template behind them.
      def end_slot
        glyph = status_glyph(status, status_message) if status
        parts = [ spinner, glyph, *glyph_templates ].compact
        return if parts.empty?

        element_tag(:span, safe_join(parts), **element_attributes(:end_slot))
      end

      # The busy spinner: decorative, the announcement speaks for it.
      def spinner
        return unless loading

        element_tag(:span, render(Community::AstryxComponentSpinner::Component.new(size: :sm)),
                    **element_attributes(:spinner, { "aria-hidden" => "true" }))
      end

      # The count, "12/280", over the box's bottom end, with a warning mark
      # while over the limit.
      def counter
        return unless counter?

        mark = element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: :"triangle-alert")),
                           **element_attributes(:counter_icon, { "aria-hidden" => "true" }))
        text = counter_format.gsub("{count}", number(count)).gsub("{limit}", number(max_length))
        attrs = { "id" => "#{input_id}-counter", "data-over" => (true if over?) }.compact
        element_tag(:div, safe_join([ mark, element_tag(:span, text, **element_attributes(:counter_value)) ]),
                    **element_attributes(:counter, attrs))
      end

      def number(count) = ActiveSupport::NumberHelper.number_to_delimited(count)

      def announcement
        element_tag(:span, "", **element_attributes(:announcement, { "role" => "status" }))
      end

      def alert
        return unless counter?

        element_tag(:span, "", **element_attributes(:alert, { "role" => "alert" }))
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
        t("community.astryx_component_text_area.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
