# frozen_string_literal: true

module Community
  module AstryxComponentFileInput
    # A field for choosing files that shows one line: an upload glyph and
    # a prompt, then the chosen names joined by ", ", with one clear
    # button. mode: :input (the default) is a box the height of a text
    # input; mode: :dropzone is a taller dashed area that also takes files
    # dragged onto it, saying "Drop files here" while they are over it. A
    # press anywhere on the box opens the browser's picker; the box's
    # visually hidden button is its tab stop and its name.
    #
    # The chosen files stay in the native file input, a dropped file
    # included, so a form post carries them under name: (name[] with
    # multiple:). accept:, max_size: and max_files: are checked in the
    # browser: a file of another type, one over the size, or the files past
    # the count are left out, and every rejection is said at once as the
    # field's error status. The label, description, marks, label tooltip
    # and status are the astryx-component-field item's. A host's status
    # wins over a rejection, as in the original (status ?? rejection).
    #
    # live_status: true is the field's status seam: the field and this box
    # render their status parts in <template>s (the box's glyph for each
    # status), and a host's script sets or clears the status by writing the
    # field's status and message values; any status it writes shows in
    # place of a rejection, which shows again when the host clears it.
    #
    # Adapted from Astryx's FileInput (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/FileInput/FileInput.tsx at v0.7.22, the clear
    # button from Field/InputClearButton.tsx, the status glyph from
    # hooks/useInputStatusIcon.tsx and the English from locales/en.json.
    #
    # @example A resume upload with a type and a size limit
    #   <%= astryx_component_file_input(id: "resume", name: "resume", label: "Resume", accept: ".pdf,.docx",
    #                                   max_size: 5 * 1024 * 1024, description: "PDF or Word document, up to 5 MB") %>
    #
    # The prompt is a browser seam too: a host's script writes the root's
    # data-community--astryx-component-file-input-placeholder-value, and the
    # box shows it while no file is chosen, and again after a clear.
    #
    # @example A status a host's script sets on the field's root
    #   <%= astryx_component_file_input(id: "resume", name: "resume", label: "Resume", live_status: true) %>
    #
    # @example A dropzone for several images
    #   <%= astryx_component_file_input(id: "photos", name: "photos", label: "Photos", mode: :dropzone, multiple: true,
    #                                   accept: "image/*", max_files: 5) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_file_input

      MODES = %i[input dropzone].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      # A width the field takes as written: a number with one of these units.
      WIDTH = /\A\d+(\.\d+)?(px|rem|em|%|ch|vw)\z/
      IDENTIFIER = "community--astryx-component-file-input"
      FIELD = Community::AstryxComponentField::Component::CONTROLLER
      # The tooltip's focus and blur actions, as they read on the box.
      FOCUS_ACTIONS = { "focus->" => "focusin->", "blur->" => "focusout->" }.freeze
      # Attributes whose tokens join when the tooltip's wiring meets the box's.
      TOKEN_LISTS = %w[class data-controller data-action].freeze
      private_constant :FOCUS_ACTIONS, :TOKEN_LISTS

      # The original's English, the default of each lookup.
      ENGLISH = {
        placeholder: "Choose file", placeholder_multiple: "Choose files", drop_hint: "Drop files here",
        clear: "Clear %{label}", clear_tip: "Clear", required: "Required",
        invalid_type: "\"%{file_name}\" is not an accepted file type", max_size: "\"%{file_name}\" exceeds %{max_size} limit",
        max_files: "Maximum %{max_files} files allowed", file_selected: "1 file selected: %{file_name}",
        files_selected: "%{count} files selected", trigger_with_files: "%{label}, %{file_names}",
        bytes: "%{size} B", kilobytes: "%{size} KB", megabytes: "%{size} MB",
        error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "name: posts the chosen files from the native input; with multiple: true it posts name[] (wrap it in a multipart form).",
        "Listen for community--astryx-component-file-input:change (detail { files, names }) to upload on choice; it fires on clear too.",
        "max_size: is in bytes; max_files: counts only with multiple: true. A rejection shows as the field's error unless status: is set.",
        "A dropzone's status floats detached under it by default; pass status_variant: :attached only for the input mode's box."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :rules
            value :messages
            value :live, from: :live_status
            value :placeholder, from: :prompt_text
            action :morphed, on: "turbo:morph-element"
          end
          controller(FIELD) { target :edge, if: :live_status }
        end
        on(:status) { controller(FIELD) { target :glyph, if: :live_status } }
        on(:glyph_template) { controller(FIELD) { target :glyph_template } }
        on :box do
          controller IDENTIFIER do
            target :box
            action :press, on: :click
            action :drag_enter, on: :dragenter, if: :dropzone?
            action :drag_over, on: :dragover, if: :dropzone?
            action :drag_leave, on: :dragleave, if: :dropzone?
            action :drop, on: :drop, if: :dropzone?
          end
        end
        on :trigger do
          controller IDENTIFIER do
            target :trigger
            action :open, on: :click
          end
        end
        on :input do
          controller IDENTIFIER do
            target :input
            action :picked, on: :change
            action :guard, on: :click
          end
        end
        on :prompt do
          controller(IDENTIFIER) { target :prompt }
        end
        on :names do
          controller(IDENTIFIER) { target :names }
        end
        on :clear do
          controller IDENTIFIER do
            action :hold, on: :mousedown
            action :clear, on: :click
          end
        end
      end

      option :id, :string, required: true,
                           doc: "The native file input's DOM id: the label's for, and the start of every other id the field renders."
      option :name, :string, doc: "The form param the files post under; multiple: adds [] when it is not there."
      option :label, :string, required: true, doc: "The field's label, always rendered for assistive technology."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :description, :string, doc: "Help text under the label, above the box."
      option :placeholder, :string, doc: "What the box says with no file chosen (\"Choose file\", \"Choose files\" with multiple:). A host's script can change it in the browser by writing the root's placeholder value."
      option :mode, :symbol, default: :input,
                             doc: "input, a box the height of a text input; dropzone, a taller dashed area that takes dragged files."
      option :accept, :string, doc: "The accepted types in the native accept grammar: \".pdf,.docx\", \"image/*\", \"image/png\"."
      option :multiple, :boolean, default: false, doc: "Whether several files can be chosen; the names show joined by \", \"."
      option :max_size, :integer, doc: "The largest file, in bytes: a larger one is left out with an error."
      option :max_files, :integer, doc: "With multiple:, the most files: the ones past it are left out with an error."
      option :required, :boolean, default: false, doc: "Shows the Required mark and describes the box's button as required."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the box, which keeps its tab stop (aria-disabled), opens nothing and posts nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the box on hover and focus, and its description."
      option :loading, :boolean, default: false, doc: "Shows a spinner, sets aria-busy, and holds picking and dropping."
      option :status, :symbol, doc: "error, warning or success: the box's edge and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol,
                              doc: "attached tucks the message under the box with a glyph in it (the input mode's default); " \
                                   "detached floats it below (the dropzone's default); tooltip shows only the glyph, a button."
      option :live_status, :boolean, default: false,
                           doc: "The status can change in the browser: a host's script writes the field's status and " \
                                "message values (astryx-component-field's live_status:); any status it writes wins over a rejection."
      option :width, ActiveModel::Type::Value.new,
                     doc: "The whole field's width: a number of pixels, or a number with px, rem, em, %, ch or vw; it never " \
                          "outgrows its container."

      validates :mode, inclusion: { in: MODES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }, allow_nil: true
      validates :max_size, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
      validates :max_files, numericality: { greater_than: 0 }, allow_nil: true

      part "astryx-component-file-input", "The control: the box, the hidden required and disabled words, and the width's style",
           states: {
             "data-mode" => { condition: "always", values: MODES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-loading" => "set when loading: is",
             "data-has-files" => "files are chosen (the controller sets it)",
             "data-rejected" => "the last choice left files out (the controller sets it)",
             "data-dragging" => "files are dragged over a dropzone (the controller sets it)"
           }
      part "astryx-component-file-input-box", "The bordered box; a press anywhere on it opens the picker"
      part "astryx-component-file-input-trigger", "The visually hidden button: the tab stop, named by the label and the names"
      part "astryx-component-file-input-input", "The native file input, hidden from assistive technology; it holds and posts the files"
      part "astryx-component-file-input-glyph", "The upload glyph, 16px in the box, 20px in a dropzone"
      part "astryx-component-file-input-prompt", "The placeholder, shown while no file is chosen; the controller rewrites it when the root's placeholder value changes"
      part "astryx-component-file-input-hint", "A dropzone's \"Drop files here\", shown while files are dragged over it"
      part "astryx-component-file-input-names", "The chosen names, joined by \", \""
      part "astryx-component-file-input-spinner", "With loading: the spinner"
      part "astryx-component-file-input-status", "The status glyph (a button with the tooltip variant)"
      part "astryx-component-file-input-glyph-template", "With live_status: the status glyph of one status, which the field's " \
                                                          "controller stamps in the glyph's place",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) },
                     "data-plain" => "the tooltip variant's glyph for a status with no message" }
      part "astryx-component-file-input-rejection-glyph", "The error glyph a rejection shows in the status glyph's place"
      part "astryx-component-file-input-clear", "The clear button's wrapper, shown while files are chosen"
      part "astryx-component-file-input-rejection", "The status a rejection shows: the field's status box, hidden until then"
      part "astryx-component-file-input-required", "The hidden \"Required\" the button is described by"
      part "astryx-component-file-input-reason", "The disabled message's hidden copy, named by the button's aria-describedby"
      part "astryx-component-file-input-width", "The width's <style> block, scoped to the field"

      # Checks the width.
      # @api private
      def before_render
        width_value
      end

      # The field round the control and the status a rejection shows.
      # @api private
      def call
        render(field) { safe_join([ control, rejection_status ].compact) }
      end

      # The control's attributes: its mode, status and states, beside the host's.
      def root_attributes
        attrs = { "data-mode" => mode.to_s, "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-loading"] = "" if loading
        super(attrs.compact)
      end

      # What the controller checks: the accepted types, whether several
      # files may be chosen, and the limits.
      # @api private
      def rules
        { accept: accept.to_s, multiple:, maxSize: max_size, maxFiles: (max_files if multiple) }.compact
      end

      # The words the controller writes, with {name}, {names} and {count}
      # for what only the browser knows.
      # @api private
      def messages
        words = {
          label:, named: say(:trigger_with_files, label:, file_names: "{names}"),
          type: say(:invalid_type, file_name: "{name}"), one: say(:file_selected, file_name: "{name}"),
          many: say(:files_selected, count: "{count}")
        }
        words[:size] = say(:max_size, file_name: "{name}", max_size: size_text(max_size)) if max_size
        words[:count] = say(:max_files, max_files:) if max_files && multiple
        words
      end

      # The prompt's words: placeholder:, or the original's English. The
      # controller's placeholder value carries them, so a host's script can
      # write new ones on the root.
      # @api private
      def prompt_text = placeholder.presence || say(multiple ? :placeholder_multiple : :placeholder)

      # Whether the box takes dragged files.
      # @api private
      def dropzone? = mode.to_sym == :dropzone

      # Whether the box takes no choice: disabled or busy.
      # @api private
      def inert? = disabled || loading

      private

      def variant = (status_variant || (dropzone? ? :detached : :attached)).to_sym
      def disabled_message? = disabled && disabled_message.present?
      def required? = required && !optional
      def required_id = "#{id}-required"
      def reason_id = "#{id}-disabled-reason"
      def rejection_id = "#{id}-rejection"

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id:, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant: variant, live_status:, **width_attributes
        )
      end

      def control
        parts = [ width_style, opener, required_tag, reason_tag ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # The box, inside Poetry's tooltip when a disabled box says why.
      def opener
        return box unless disabled_message?

        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(compose: true) { |wiring| box(tip: tip_wiring(wiring)) }
          disabled_message
        end
      end

      # The tooltip's wiring goes on the box, so hover anywhere on it opens
      # it, and so does focus on the button inside: the focus and blur
      # actions become focusin and focusout.
      def tip_wiring(wiring)
        data = wiring.fetch(:data, {}).to_h { |key, value| [ "data-#{key.to_s.dasherize}", value ] }
        attrs = wiring.except(:data).transform_keys(&:to_s).merge(data)
        attrs["data-action"] = attrs["data-action"].to_s.gsub(Regexp.union(FOCUS_ACTIONS.keys), FOCUS_ACTIONS)
        attrs.compact_blank
      end

      # The box: the hidden button and input, then the glyph, the words,
      # the spinner, the status glyphs and the clear button.
      def box(tip: nil)
        parts = [ trigger_tag, input_tag, glyph, prompt, hint, names_tag, spinner, (status_glyph(status, status_message) if status), *glyph_templates, rejection_glyph, clear_button ]
        attrs = element_attributes(:box).transform_keys(&:to_s)
        attrs = joined(attrs, tip) if tip
        element_tag(:div, safe_join(parts.compact), **attrs)
      end

      def joined(own, other)
        other.each_with_object(own.dup) do |(key, value), merged|
          merged[key] = TOKEN_LISTS.include?(key) && merged[key].present? ? "#{merged[key]} #{value}" : value
        end
      end

      # The tab stop: a real button, visually hidden, named by the label
      # (and the names, once chosen) and described by the field's words.
      def trigger_tag
        wired = field.control_attributes
        described = [ wired["aria-describedby"], (required_id if required?), (reason_id if disabled_message?) ].compact.join(" ")
        attrs = { "type" => "button", "aria-label" => label, "aria-describedby" => described.presence }
        attrs["aria-invalid"] = "true" if wired["aria-invalid"]
        attrs["aria-disabled"] = "true" if inert?
        attrs["aria-busy"] = "true" if loading
        element_tag(:button, "", **element_attributes(:trigger, attrs.compact))
      end

      # The native input: out of the tab order and hidden from assistive
      # technology, the label's target, and what the form posts. Disabled,
      # it posts nothing and a press on the label opens nothing.
      def input_tag
        attrs = { "type" => "file", "id" => id, "name" => input_name, "accept" => accept.presence, "aria-hidden" => "true",
                  "tabindex" => "-1" }
        attrs["multiple"] = true if multiple
        attrs["disabled"] = true if disabled
        element_tag(:input, **element_attributes(:input, attrs.compact))
      end

      def input_name
        return if name.blank?

        multiple && !name.end_with?("[]") ? "#{name}[]" : name
      end

      def glyph
        return if loading

        element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: :upload)), **element_attributes(:glyph, { "aria-hidden" => "true" }))
      end

      def prompt
        return if loading && dropzone?

        element_tag(:span, prompt_text, **element_attributes(:prompt))
      end

      def hint
        return unless dropzone? && !inert?

        element_tag(:span, say(:drop_hint), **element_attributes(:hint))
      end

      def names_tag
        element_tag(:span, "", **element_attributes(:names))
      end

      def spinner
        return unless loading

        element_tag(:span, render(Community::AstryxComponentSpinner::Component.new(size: dropzone? ? :md : :sm)),
                    **element_attributes(:spinner, { "aria-hidden" => "true" }))
      end

      # Whether the box shows a status glyph: with the tooltip variant, or
      # attached in an input-mode box that is not busy. A dropzone shows only
      # the tooltip's button.
      def glyph_shown? = variant == :tooltip || (variant == :attached && !dropzone? && !loading)

      # The status glyph inside the box: plain beside an attached message,
      # a button that shows the message for the tooltip variant, none for a
      # detached one.
      def status_glyph(type, message)
        return unless glyph_shown?

        glyph = render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(type.to_sym)))
        if variant == :tooltip && message.present?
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
        return [] unless live_status && glyph_shown?

        STATUSES.flat_map do |type|
          if variant == :tooltip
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

      # The error glyph a rejection shows in an input-mode box, unless the
      # message floats detached under it. With live_status it is always drawn,
      # and shown only while the rejection is (a host's status wins over it).
      def rejection_glyph
        return if (status && !live_status) || inert? || dropzone? || variant == :detached

        element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(:error))),
                    **element_attributes(:rejection_glyph, { "aria-hidden" => "true" }))
      end

      # The clear button: a ghost icon button with the original's "Clear"
      # tooltip, named "Clear <label>"; shown while files are chosen.
      def clear_button
        return if inert?

        tip = render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200,
                                                        content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(variant: :ghost, size: :"icon-xs", label: say(:clear, label:)) do
            render(Poetry::Ui::Icon::Component.new(name: :x))
          end
          say(:clear_tip)
        end
        element_tag(:div, tip, **element_attributes(:clear))
      end

      # The status a rejection shows: the field's status box in its
      # variant, hidden until the controller writes the rejection into it;
      # with the tooltip variant, a message for assistive technology only.
      # A host's status: wins over it, as in the original; with
      # live_status the box is always there, for a host status that clears.
      def rejection_status
        return if (status && !live_status) || inert?

        attrs = { "id" => rejection_id, "hidden" => true }
        if variant == :tooltip
          return element_tag(:span, "", **element_attributes(:rejection, attrs.merge("data-variant" => "message")))
        end

        render(Community::AstryxComponentFieldStatus::Component.new(
                 type: "error", message: say(:invalid_type, file_name: ""), variant: variant.to_s,
                 **attrs.merge("data-astryx-component-file-input-rejection" => "").symbolize_keys
               ))
      end

      def required_tag
        return unless required?

        element_tag(:span, say(:required), **element_attributes(:required, { "id" => required_id, "hidden" => true }))
      end

      def reason_tag
        return unless disabled_message?

        element_tag(:span, disabled_message, **element_attributes(:reason, { "id" => reason_id, "hidden" => true }))
      end

      # A size as the original writes it: bytes below a kilobyte, else
      # kilobytes or megabytes to one place.
      def size_text(bytes)
        if bytes < 1024 then say(:bytes, size: bytes)
        elsif bytes < 1024 * 1024 then say(:kilobytes, size: "%.1f" % (bytes / 1024.0))
        else say(:megabytes, size: "%.1f" % (bytes / 1_048_576.0))
        end
      end

      # The field's width scope, when width: is set.
      def width_attributes
        width_value ? { "data-astryx-component-file-input-width": width_scope } : {}
      end

      # The width's <style> block, scoped to the field. The value is a
      # number and a unit from a fixed list, so nothing a caller passes can
      # close the rule or the element.
      def width_style
        return unless width_value

        sheet = "[data-astryx-component-file-input-width=\"#{width_scope}\"] { width: #{width_value}; max-width: 100%; }"
        element_tag(:style, sheet.html_safe, **element_attributes(:width, { "nonce" => style_nonce }.compact)) # rubocop:disable Rails/OutputSafety -- a number and a listed unit
      end

      # Named for the value, so two fields of one width share one name.
      def width_scope = @width_scope ||= Digest::SHA256.hexdigest(width_value)[0, 12]

      # width: as CSS: a number of pixels, or a number with a listed unit.
      def width_value
        return @width_value if defined?(@width_value)

        @width_value = case width
        when nil, "" then nil
        when Numeric then pixels(width)
        else
          written = width.to_s.strip
          written.match?(WIDTH) ? written : refuse("width: #{width.inspect[0, 40]} is not a number or a number with px, rem, em, %, ch or vw")
        end
      end

      # A finite number of zero or more as CSS pixels.
      def pixels(value)
        return refuse("width: #{value.inspect} is not a finite number of zero or more") unless value.real? && value.to_f.finite? && !value.negative?

        "#{value.is_a?(Integer) ? value : value.to_f.to_s.delete_suffix(".0")}px"
      end

      # Raises in development and test; logs elsewhere and leaves the width
      # unset.
      def refuse(message)
        message = "astryx_component_file_input #{message}"
        raise ArgumentError, message if strict_passthrough?

        log_misuse(message)
        nil
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no request or session to keep one in (a broadcast rendered in a
      # job).
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end

      def say(key, **values)
        t("community.astryx_component_file_input.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
