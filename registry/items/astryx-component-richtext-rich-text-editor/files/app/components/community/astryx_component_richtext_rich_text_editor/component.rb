# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentRichtextRichTextEditor
    # A rich text field: a label, a description and a status round a
    # bordered surface where text is written with headings, quotes, lists,
    # links, inline formats and code blocks. Markdown shortcuts work as you
    # type ("# " a heading, "- " a list, "> " a quote, "```" a code block,
    # "---" a rule, **bold**, `code`), Tab indents, and Escape then Tab
    # leaves the editor.
    #
    # The value is the document as Lexical serializes it (the JSON of
    # editorState.toJSON()). The server draws it (Document) so the page
    # shows it before the script runs; the controller then loads Lexical,
    # an MIT editor engine by Meta, as ES modules (from jsDelivr unless
    # library: points elsewhere) and makes the surface editable. Each change
    # writes the JSON to the hidden field name: posts and dispatches
    # community--astryx-component-richtext-rich-text-editor:change with
    # { value }.
    #
    # with_toolbar adds the formatting toolbar along the top: undo, redo,
    # the block format, bold, italic, underline, strikethrough, inline code
    # and a link popover (Cmd/Ctrl+K); its block lands after them.
    #
    # Adapted from Astryx's RichTextEditor and RichTextEditorToolbar (MIT,
    # Copyright (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/richtext/src/RichTextEditor.tsx, RichTextEditorToolbar.tsx,
    # editorTheme.ts, linkUtils.ts, linkEditing.ts, linkForm.tsx,
    # RichTextEditorAutoLinkPlugin.tsx and internal/ToolbarLinkPopover.tsx at
    # v0.7.22, the surface from packages/core/src/Field/inputStyles.stylex.ts.
    #
    # @example Release notes with the toolbar
    #   <%= astryx_component_richtext_rich_text_editor(id: "notes", name: "post[body]", label: "Release notes",
    #                                                 placeholder: "Write an update…", min_height: 112) do |editor| %>
    #     <% editor.with_toolbar %>
    #   <% end %>
    #
    # @example A saved document, links typed as text become links
    #   <%= astryx_component_richtext_rich_text_editor(id: "brief", name: "brief", label: "Brief",
    #                                                 value: @brief.body_json, auto_link: true) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_richtext_rich_text_editor

      SIZES = %i[sm md lg].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      HEADING_LEVELS = %i[h1 h2 h3].freeze
      DEFAULT_MIN_HEIGHT = "4.5rem"
      # Lexical 0.52.0, one ES module per package; %{package} is the
      # package's name (lexical, @lexical/rich-text, ...).
      DEFAULT_LIBRARY = "https://cdn.jsdelivr.net/npm/%{package}@0.52.0/+esm"
      LENGTH = %r{\A[ \w%.,()+*/-]+\z}
      LOADS = /url\s*\(/i

      # The inline toggles, in the original's order, with their glyphs.
      FORMATS = { bold: :bold, italic: :italic, underline: :underline, strikethrough: :strikethrough,
                  code: :code }.freeze
      BUTTON_SIZES = { sm: :"icon-sm", md: :icon, lg: :"icon-lg" }.freeze

      # The original's English, the default of each lookup.
      ENGLISH = {
        tab_escape_hint: "Press Escape then Tab to move focus out of the editor.",
        toolbar: "Text formatting", actions: "Formatting actions", undo: "Undo", redo: "Redo",
        history_divider: "History and block formats", format_divider: "Block and inline formats",
        block_format: "Block format", paragraph: "Paragraph", h1: "Heading 1", h2: "Heading 2", h3: "Heading 3",
        bullet: "Bulleted list", number: "Numbered list", quote: "Block quote",
        bold: "Bold", italic: "Italic", underline: "Underline", strikethrough: "Strikethrough", code: "Inline code",
        link: "Link", insert_link: "Insert link", edit_link: "Edit link", url: "URL", url_placeholder: "example.com",
        invalid_url: "Enter a valid http, https, mailto, or tel URL.", remove_link: "Remove link", cancel: "Cancel",
        add_link: "Add link", update_link: "Update link",
        remaining: "%{count} characters remaining", over: "%{count} characters over the limit",
        error: "Error details", warning: "Warning details", success: "Success details", task: "Task"
      }.freeze

      AGENT_RULES = [
        "value: is the Lexical editor state JSON (a String or a Hash); name: posts the edited JSON from a hidden field.",
        "Render stored content elsewhere with Community::AstryxComponentRichtextRichTextEditor::Document.new(json).to_html " \
        "inside an element with the class Document::SCOPE.",
        "with_toolbar adds the formatting toolbar; its block is extra controls after the built-in ones."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-richtext-rich-text-editor" do
            register
            value :theme
            value :library
            value :editable, from: :editable?
            value :disabled
            value :auto_link
            value :autofocus
            value :new_tab_links, from: :new_tab_links?
            value :max_length, if: :max_length
            value :words
          end
        end
        on :content do
          controller(:"community--astryx-component-richtext-rich-text-editor") { target :content }
        end
        on :placeholder do
          controller(:"community--astryx-component-richtext-rich-text-editor") { target :placeholder }
        end
        on :value do
          controller(:"community--astryx-component-richtext-rich-text-editor") { target :value }
        end
        on :count do
          controller(:"community--astryx-component-richtext-rich-text-editor") { target :count }
        end
        on :counter do
          controller(:"community--astryx-component-richtext-rich-text-editor") { target :counter }
        end
        on :counter_live do
          controller(:"community--astryx-component-richtext-rich-text-editor") { target :live }
        end
      end

      option :id, :string, doc: "The editable surface's DOM id, and the start of every other id the field renders."
      option :label, :string, required: true, doc: "The field's label, always rendered for assistive technology."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the editor."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :name, :string, doc: "The form param the document's JSON posts under, from a hidden field; absent while disabled."
      option :value, ActiveModel::Type::Value.new,
             doc: "The document at load: Lexical's serialized editor state, as a JSON String or a Hash. Blank is empty."
      option :placeholder, :string, doc: "Shown while the document is one empty paragraph."
      option :read_only, :boolean, default: false,
                                   doc: "Shows the document at full strength, in the tab order and announced read-only; nothing edits it."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field, takes it out of the tab order, makes its links inert and posts nothing."
      option :status, :symbol, doc: "error, warning or success: the edge colour and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the field with a glyph inside it; detached " \
                                            "floats it below; tooltip shows only the glyph, a button that shows the message."
      option :size, :symbol, default: :md, doc: "sm, md or lg: lg adds 4px above and below the text."
      option :width, ActiveModel::Type::Value.new,
             doc: "The field's width: a number of pixels or a CSS length (\"32rem\"); never wider than its container."
      option :min_height, ActiveModel::Type::Value.new, default: DEFAULT_MIN_HEIGHT,
                                                        doc: "The writing area's minimum height: pixels or a CSS length."
      option :max_length, :integer,
             doc: "Shows a \"count/max\" counter under the field, in the error colour past the limit; typing is not stopped."
      option :auto_link, :boolean, default: false,
                                   doc: "Turns typed or pasted web addresses and email addresses into links that open in a new tab."
      option :autofocus, :boolean, default: false, doc: "Focuses the editor once it is ready."
      option :tab_escape_hint, :string, doc: "The hidden hint about Escape then Tab; \"\" leaves it out."
      option :library, :string, default: DEFAULT_LIBRARY,
                                doc: "Where Lexical loads from, with %{package} for each package's name; \"%{package}\" " \
                                     "loads the bare names a host pins in its importmap."

      renders_one :toolbar,
                  doc: "The formatting toolbar along the top: label: (\"Text formatting\"), heading_levels: (h1, h2, h3), " \
                       "size: (:sm, :md, :lg; sm), link: (true) and new_tab_links: (true); the block is controls after the built-in ones.",
                  renders: lambda { |label: nil, heading_levels: HEADING_LEVELS, size: :sm, link: true, new_tab_links: true, &block|
                    @toolbar_options = { label:, heading_levels: Array(heading_levels).map(&:to_sym) & HEADING_LEVELS,
                                         size: size.to_sym, link:, new_tab_links: }
                    @toolbar_block = block
                    nil
                  }

      validates :size, inclusion: { in: SIZES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }

      part "astryx-component-richtext-rich-text-editor", "The root: the field, the hidden value and the hint",
           states: {
             "data-size" => { condition: "always - the size", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-readonly" => "set when read_only: is",
             "data-ready" => "Lexical is mounted (the controller sets it)",
             "data-astryx-component-richtext-rich-text-editor-sizing" => "set with width: or min_height: - the name its <style> block is scoped to"
           }
      part "astryx-component-richtext-rich-text-editor-box", "The bordered surface: the toolbar, the writing area and the status glyph",
           states: { "data-size" => { condition: "always - the size", values: SIZES.map(&:to_s) } }
      part "astryx-component-richtext-rich-text-editor-body", "The writing area's padding round the document and the placeholder"
      part "astryx-component-richtext-rich-text-editor-content", "The editable document, role=textbox"
      part "astryx-component-richtext-rich-text-editor-placeholder", "The placeholder over an empty document"
      part "astryx-component-richtext-rich-text-editor-status", "The status glyph (a button with the tooltip variant)"
      part "astryx-component-richtext-rich-text-editor-counter", "The count under the field with max_length:",
           states: { "data-over" => "the count is past max_length (the controller flips it)" }
      part "astryx-component-richtext-rich-text-editor-count", "The visible count/max"
      part "astryx-component-richtext-rich-text-editor-counter-live", "The polite region saying what is left, from 80% of the limit"
      part "astryx-component-richtext-rich-text-editor-value", "The hidden field holding the document's JSON"
      part "astryx-component-richtext-rich-text-editor-hint", "The hidden hint about Escape then Tab"
      part "astryx-component-richtext-rich-text-editor-actions", "The toolbar's controls, role=group, scrolling sideways when tight"
      part "astryx-component-richtext-rich-text-editor-block", "The block format selector's slot"
      part "astryx-component-richtext-rich-text-editor-link-form", "The link popover's row: the address field and its buttons"
      part "astryx-component-richtext-rich-text-editor-link-field", "The link popover's address field and its error"
      part "astryx-component-richtext-rich-text-editor-link-error", "The link popover's error, hidden until an address is refused"

      # The root: the sizing block, the field, the hidden value and the hint.
      # @api private
      def call
        content
        parts = [ sizing_style, render(field) { control }, value_input, hint ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # The root's size, status and states, beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-readonly"] = "" if read_only && !disabled
        attrs["data-astryx-component-richtext-rich-text-editor-sizing"] = sizing_scope if sizing_rules.any?
        super(attrs.compact)
      end

      # The editable surface's id.
      def editor_id = @editor_id ||= id.presence || poetry_instance_id("astryx-component-richtext-rich-text-editor")

      # The stored document, read and drawn on the server.
      def document = @document ||= Document.new(value, disabled:)

      # The classes Lexical gives the nodes it draws: the ones Document uses.
      # @api private
      def theme = Document::THEME

      # @api private
      def editable? = !disabled && !read_only

      # Whether links the toolbar writes open in a new tab.
      # @api private
      def new_tab_links? = toolbar? ? @toolbar_options[:new_tab_links] != false : true

      # The words the controller writes: the link popover's, the counter's.
      # @api private
      def words
        {
          insertLink: say(:insert_link), editLink: say(:edit_link), invalidUrl: say(:invalid_url),
          remaining: say(:remaining, count: "%{count}"), over: say(:over, count: "%{count}"), task: say(:task)
        }
      end

      private

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id: editor_id, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant:, group: true
        )
      end

      # The surface, then the counter.
      def control = safe_join([ box, counter ].compact)

      def box
        inner = [ (toolbar_markup if toolbar?), body, status_glyph ].compact
        element_tag(:div, safe_join(inner), **element_attributes(:box, { "data-size" => size.to_s, "data-status" => status&.to_s }.compact))
      end

      def body
        element_tag(:div, safe_join([ content_tag_for_document, placeholder_tag ].compact), **element_attributes(:body))
      end

      # The document in the editable root: drawn now, made editable by the
      # controller once Lexical is ready.
      def content_tag_for_document
        attrs = field.control_attributes.merge(
          "role" => "textbox", "aria-multiline" => "true", "contenteditable" => "false",
          "aria-placeholder" => placeholder.presence,
          "aria-readonly" => ("true" if read_only && !disabled),
          "aria-disabled" => ("true" if disabled),
          "tabindex" => tab_index,
          "spellcheck" => "true"
        )
        attrs["aria-describedby"] = described_by
        element_tag(:div, document.to_html, **element_attributes(:content, attrs.compact))
      end

      # Disabled leaves the tab order; read-only stays in it.
      def tab_index
        if disabled then "-1"
        elsif read_only then "0"
        end
      end

      def described_by
        own = field.control_attributes["aria-describedby"]
        [ own, (counter_id if max_length), (hint_id if hint?) ].compact_blank.join(" ").presence
      end

      def placeholder_tag
        return if placeholder.blank?

        attrs = { "aria-hidden" => "true", "hidden" => (true unless document.empty?) }
        element_tag(:div, placeholder, **element_attributes(:placeholder, attrs.compact))
      end

      # The status glyph inside the surface: plain beside an attached
      # message, a button that shows the message for the tooltip variant,
      # none for a detached one.
      def status_glyph
        return unless status && status_variant.to_sym != :detached

        glyph = render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(status.to_sym)))
        if status_variant.to_sym == :tooltip && status_message.present?
          return element_tag(:span, status_tip(glyph), **element_attributes(:status, { "data-status" => status.to_s }))
        end

        element_tag(:span, glyph, **element_attributes(:status, { "data-status" => status.to_s, "aria-hidden" => "true" }))
      end

      def status_tip(glyph)
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, content_class: "astryx-component-tooltip")) do |tip|
          tip.with_trigger(variant: :ghost, size: :"icon-xs", label: say(status.to_sym)) { glyph }
          status_message
        end
      end

      # The count under the field: "count/max", and what is left once 80%
      # is used, for assistive technology.
      def counter
        return unless max_length

        used = document.text.length
        live = if used > max_length then say(:over, count: used - max_length)
        elsif used >= max_length * 0.8 then say(:remaining, count: max_length - used)
        end
        count = element_tag(:span, "#{used}/#{max_length}", **element_attributes(:count))
        region = element_tag(:span, live || "", **element_attributes(:counter_live, { "aria-live" => "polite" }))
        element_tag(:div, safe_join([ count, region ]),
                    **element_attributes(:counter, { "id" => counter_id, "data-over" => ("" if used > max_length) }.compact))
      end

      def counter_id = "#{editor_id}-counter"
      def hint_id = "#{editor_id}-hint"

      def hint? = editable? && tab_escape_hint != ""

      def hint
        return unless hint?

        element_tag(:span, tab_escape_hint.presence || say(:tab_escape_hint), **element_attributes(:hint, { "id" => hint_id }))
      end

      # The JSON the form posts: what the server was given, then what the
      # controller writes on each change.
      def value_input
        json = value.is_a?(String) || value.nil? ? value.to_s : value.to_json
        attrs = { "type" => "hidden", "name" => (name.presence unless disabled), "value" => json, "id" => "#{editor_id}-value" }
        element_tag(:input, **element_attributes(:value, attrs.compact))
      end

      # --- the toolbar ---

      def toolbar_markup
        options = @toolbar_options
        bar = Community::AstryxComponentToolbar::Component.new(label: options[:label].presence || say(:toolbar),
                                                              size: options[:size], id: "#{editor_id}-toolbar")
        render(bar) do |toolbar|
          toolbar.with_start_content { actions(options) }
          nil
        end
      end

      def actions(options)
        size = options[:size]
        extra = capture(&@toolbar_block) if @toolbar_block
        items = [
          history(:undo, size), history(:redo, size), divider(:history_divider), block_selector(options),
          divider(:format_divider), *FORMATS.map { |format, icon| toggle(format, icon, size) },
          (link_control(size) if options[:link]),
          (divider(nil) if extra.present?), extra.presence
        ]
        element_tag(:div, safe_join(items.compact), **element_attributes(:actions, { "role" => "group", "aria-label" => say(:actions) }))
      end

      def action_data(kind) = { "data-astryx-component-richtext-rich-text-editor-action": kind.to_s }

      # Undo or redo: a ghost icon button with a tooltip, disabled until
      # there is something to undo.
      def history(kind, size)
        glyph = render(Poetry::Ui::Icon::Component.new(name: kind == :undo ? :"undo-2" : :"redo-2"))
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, content_class: "astryx-component-tooltip")) do |tip|
          tip.with_trigger(variant: :ghost, size: BUTTON_SIZES.fetch(size, :"icon-sm"), label: say(kind), disabled: true,
                           **action_data(kind)) { glyph }
          say(kind)
        end
      end

      def divider(key)
        attrs = key ? { decorative: false, "aria-label": say(key) } : {}
        render(Poetry::Ui::Separator::Component.new(orientation: :vertical, **attrs))
      end

      def block_selector(options)
        rows = [ { value: "paragraph", label: say(:paragraph), icon: :pilcrow } ]
        rows += options[:heading_levels].map { |level| { value: level.to_s, label: say(level), icon: :"heading-#{level.to_s[1]}" } }
        rows += [ { value: "bullet", label: say(:bullet), icon: :list }, { value: "number", label: say(:number), icon: :"list-ordered" },
                  { value: "quote", label: say(:quote), icon: :quote } ]
        selector = Community::AstryxComponentSelector::Component.new(
          id: "#{editor_id}-block", label: say(:block_format), label_hidden: true, variant: :ghost, size: options[:size],
          value: "paragraph", options: rows, disabled: !editable?
        )
        element_tag(:div, render(selector), **element_attributes(:block))
      end

      # An inline format: a ghost icon button that shows itself pressed
      # while the selection has the format.
      def toggle(format, icon, size)
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: BUTTON_SIZES.fetch(size, :"icon-sm"), label: say(format),
                                                 disabled: !editable?, "aria-pressed": "false", **action_data(format))) do
          render(Poetry::Ui::Icon::Component.new(name: icon))
        end
      end

      # The link toggle opens a popover above it with the address field.
      def link_control(size)
        popover = Poetry::Ui::Popover::Component.new(
          side: :top, align: :start, side_offset: 4, label: say(:insert_link),
          content_class: "astryx-component-popover astryx-component-button astryx-component-popover-padding-2 " \
                         "astryx-component-popover-width-80"
        )
        render(popover) do |panel|
          panel.with_trigger(variant: :ghost, size: BUTTON_SIZES.fetch(size, :"icon-sm"), label: say(:link), disabled: !editable?,
                             "aria-pressed": "false", **action_data(:link)) do
            render(Poetry::Ui::Icon::Component.new(name: :link))
          end
          link_form(size)
        end
      end

      def link_form(size)
        field = render(Community::AstryxComponentTextInput::Component.new(
                         id: "#{editor_id}-link-url", label: say(:url), label_hidden: true, size:, type: :url,
                         placeholder: say(:url_placeholder), autocomplete: "url", spellcheck: false,
                         described_by: "#{editor_id}-link-error"
                       ))
        error = render(Community::AstryxComponentFieldStatus::Component.new(type: "error", message: say(:invalid_url),
                                                                            variant: "detached", id: "#{editor_id}-link-error"))
        error = element_tag(:div, error, **element_attributes(:link_error, { "hidden" => true }))
        column = element_tag(:div, safe_join([ field, error ]), **element_attributes(:link_field))
        buttons = [
          form_button(:add_link, :apply, :check, size), form_button(:update_link, :update, :check, size, hidden: true),
          form_button(:remove_link, :remove, :unlink, size, hidden: true), form_button(:cancel, :cancel, :x, size)
        ]
        element_tag(:div, safe_join([ column, *buttons ]), **element_attributes(:link_form))
      end

      def form_button(word, kind, icon, size, hidden: false)
        glyph = render(Poetry::Ui::Icon::Component.new(name: icon))
        tip = render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, content_class: "astryx-component-tooltip")) do |bubble|
          bubble.with_trigger(variant: :ghost, size: BUTTON_SIZES.fetch(size, :"icon-sm"), label: say(word), **action_data(kind)) { glyph }
          say(word)
        end
        content_tag(:span, tip, "data-astryx-component-richtext-rich-text-editor-button": kind.to_s, hidden: (true if hidden))
      end

      # --- width and minimum height ---

      # The <style> block sizing this field, scoped by name. Each value
      # passed LENGTH, so nothing in it can close the element or the rule.
      def sizing_style
        return if sizing_rules.empty?

        sheet = "[data-astryx-component-richtext-rich-text-editor-sizing=\"#{sizing_scope}\"] { #{sizing_rules.join(" ")} }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- the values are held to LENGTH
      end

      def sizing_rules
        @sizing_rules ||= begin
          rules = []
          width_css = length_value(width, :width)
          min_css = length_value(min_height, :min_height)
          rules << "width: #{width_css};" if width_css
          rules << "--astryx-component-richtext-rich-text-editor-min-height: #{min_css};" if min_css && min_css != DEFAULT_MIN_HEIGHT
          rules
        end
      end

      # Named for its rules, so two fields sized alike share one name.
      def sizing_scope = @sizing_scope ||= Digest::SHA256.hexdigest(sizing_rules.join)[0, 12]

      # A number is pixels, a string a CSS length; anything else is refused
      # and logged.
      def length_value(given, option)
        case given
        when nil then nil
        when Integer then given.negative? ? refuse(option, given) : "#{given}px"
        when Numeric then given.to_f.finite? && !given.to_f.negative? ? "#{given.to_f.to_s.delete_suffix(".0")}px" : refuse(option, given)
        when String, Symbol then length?(given.to_s.strip) ? given.to_s.strip : refuse(option, given)
        else refuse(option, given)
        end
      end

      def length?(text)
        text.match?(LENGTH) && text.match?(/\S/) && !text.match?(LOADS) && balanced?(text)
      end

      def balanced?(text)
        depth = 0
        text.each_char do |char|
          depth += { "(" => 1, ")" => -1 }.fetch(char, 0)
          return false if depth.negative?
        end
        depth.zero?
      end

      def refuse(option, given)
        Rails.logger.warn("astryx_component_richtext_rich_text_editor refused #{option}: #{given.inspect[0, 80]} " \
                          "(a number of pixels or a CSS length: 480, \"30rem\", \"calc(100% - 2rem)\")")
        nil
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no request or session to keep one in.
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end

      def say(key, **values)
        t("community.astryx_component_richtext_rich_text_editor.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
