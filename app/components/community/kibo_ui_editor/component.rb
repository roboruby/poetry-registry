# frozen_string_literal: true

module Community
  module KiboUiEditor
    # A rich text editor: headings, paragraphs, bullet, numbered and to-do
    # lists, quotes, code blocks, tables, links and inline marks, with a
    # placeholder, a character limit and a word or character count. Select
    # text for the bubble menu (the "Text" and "Format" selectors, a link
    # and clear formatting), rest on an empty line for the floating menu,
    # and type "/" for the slash command menu, filtered as you type.
    #
    # The server draws the document (Document), so the page shows it before
    # the script runs; the controller then loads the tiptap editor engine
    # (MIT) as ES modules and takes over the same element. Each change
    # writes the document to the hidden field name: posts and dispatches
    # community--kibo-ui-editor:update with { json, html }.
    #
    # Adapted from Kibo UI's editor (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The React version
    # composes the provider, the menus and the count as parts; here they
    # are slots of one component, their buttons Poetry's Button, Popover,
    # Separator and Command.
    #
    # @example The docs example: menus and a word count
    #   <div class="relative h-96 p-8">
    #     <%= kibo_ui_editor(value: @post.body_json, placeholder: "Start typing...", name: "post[body]",
    #                        class: "h-full w-full overflow-y-auto rounded-lg border bg-background p-4") do |editor| %>
    #       <% editor.with_floating_menu %>
    #       <% editor.with_bubble_menu %>
    #       <% editor.with_count(kind: :words) { "Words: " } %>
    #     <% end %>
    #   </div>
    #
    # @example HTML in, HTML out, at most 280 characters
    #   <%= kibo_ui_editor(value: "<p>Hello</p>", name: "note", post_as: :html, limit: 280) do |editor| %>
    #     <% editor.with_count(kind: :characters) { "Characters: " } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_editor

      TIPTAP_VERSION = "3.35.2"
      # Every package the engine reaches, pinned, so each loads once: two
      # copies of prosemirror-model break the editor.
      PINS = (%w[
        core pm starter-kit extension-blockquote extension-bold extension-bubble-menu extension-code
        extension-code-block extension-code-block-lowlight extension-document extension-floating-menu
        extension-hard-break extension-heading extension-horizontal-rule extension-italic extension-link
        extension-list extension-paragraph extension-strike extension-subscript extension-superscript
        extension-table extension-text extension-text-style extension-typography extension-underline extensions
        suggestion
      ].map { "@tiptap/#{_1}@#{TIPTAP_VERSION}" } + %w[
        prosemirror-model@1.25.13 prosemirror-transform@1.13.0 prosemirror-state@1.4.4 prosemirror-view@1.44.3
        prosemirror-commands@1.7.2 prosemirror-keymap@1.2.3 prosemirror-history@1.5.3 prosemirror-schema-list@1.6.1
        prosemirror-dropcursor@1.8.4 prosemirror-gapcursor@1.4.1 prosemirror-tables@1.8.5 @floating-ui/dom@1.8.0
        linkifyjs@4.4.0 highlight.js@11.11.1 lowlight@3.3.0
      ]).freeze
      # %{package} is a package's name, %{version} its version.
      DEFAULT_LIBRARY = "https://esm.sh/%{package}@%{version}?deps=#{PINS.join(",")}".freeze

      # The block types the menus set, with their glyphs.
      NODES = {
        text: :"text-align-start", heading_1: :"heading-1", heading_2: :"heading-2", heading_3: :"heading-3",
        bullet_list: :list, ordered_list: :"list-ordered", task_list: :"square-check-big", quote: :"text-quote",
        code: :code, table: :table
      }.freeze
      # The inline marks the Format selector toggles, with their glyphs.
      FORMATS = {
        bold: :bold, italic: :italic, underline: :underline, strike: :strikethrough, code: :code,
        superscript: :superscript, subscript: :subscript
      }.freeze
      FLOATING_NODES = %i[heading_1 bullet_list quote code table].freeze
      TEXT_NODES = %i[text heading_1 heading_2 heading_3 bullet_list ordered_list task_list quote code].freeze
      # The slash menu's commands, in order, with the words that find them.
      SLASH = {
        text: %w[p paragraph], task_list: %w[todo task list check checkbox], heading_1: %w[title big large],
        heading_2: %w[subtitle medium], heading_3: %w[subtitle small], bullet_list: %w[unordered point],
        ordered_list: %w[ordered], quote: %w[blockquote], code: %w[codeblock], table: %w[table]
      }.freeze
      COUNTS = %i[words characters].freeze
      POSTS = %i[json html].freeze

      # The original's English, the default of each lookup.
      ENGLISH = {
        label: "Editor", text: "Text", heading_1: "Heading 1", heading_2: "Heading 2", heading_3: "Heading 3",
        bullet_list: "Bullet List", ordered_list: "Numbered List", task_list: "To-do List", quote: "Quote", code: "Code",
        table: "Table", format: "Format", bold: "Bold", italic: "Italic", underline: "Underline", strike: "Strikethrough",
        code_mark: "Code", superscript: "Superscript", subscript: "Subscript", link: "Link", link_url: "Link URL",
        link_placeholder: "Paste a link", apply_link: "Apply link", remove_link: "Remove link",
        clear_formatting: "Clear Formatting", no_results: "No results", commands: "Commands",
        task_item: "Task item checkbox for %{text}",
        text_description: "Just start typing with plain text.", task_list_description: "Track tasks with a to-do list.",
        heading_1_description: "Big section heading.", heading_2_description: "Medium section heading.",
        heading_3_description: "Small section heading.", bullet_list_description: "Create a simple bullet list.",
        ordered_list_description: "Create a list with numbering.", quote_description: "Capture a quote.",
        code_description: "Capture a code snippet.", table_description: "Add a table view to organize data."
      }.freeze

      AGENT_RULES = [
        "value: is the editor's JSON document (a Hash) or HTML; name: posts it from a hidden field (post_as: :json or :html).",
        "with_floating_menu, with_bubble_menu and with_count(kind: :words) { \"Words: \" } add the parts; " \
        "the slash menu is always on.",
        "Render stored content read-only with Community::KiboUiEditor::Document.new(value).to_html."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--kibo-ui-editor" do
            register
            value :library
            value :content, from: :json_content, if: :json_content
            value :placeholder
            value :limit, if: :limit
            value :classes, from: :node_classes
            value :post_as, from: :post_as_name
            value :count_kind, from: :count_kind_name
            value :editable, from: :editable?
          end
        end
        on :document do
          controller(:"community--kibo-ui-editor") { target :document }
        end
        on :floating_menu do
          controller(:"community--kibo-ui-editor") { target :floating }
        end
        on :bubble_menu do
          controller(:"community--kibo-ui-editor") { target :bubble }
        end
        on :slash_menu do
          controller(:"community--kibo-ui-editor") { target :slash }
        end
        on :count_value do
          controller(:"community--kibo-ui-editor") { target :count }
        end
        on :value do
          controller(:"community--kibo-ui-editor") { target :value }
        end
      end

      option :id, :string, doc: "The root's DOM id, and the start of its parts' ids."
      option :value, ActiveModel::Type::Value.new,
             doc: "The document at load: the editor's JSON (a Hash, or a String holding it) or HTML. Blank is empty."
      option :placeholder, :string, doc: "Shown while the document is empty."
      option :limit, :integer, doc: "The most characters the document may hold; typing past it is refused."
      option :name, :string, doc: "The form param the document posts under, from a hidden field."
      option :post_as, :symbol, default: :json, doc: "json or html: what the hidden field holds."
      option :label, :string, doc: "The editable area's accessible name (\"Editor\" by default)."
      option :editable, :boolean, default: true, doc: "false shows the document read-only."
      option :library, :string, default: DEFAULT_LIBRARY,
                                doc: "Where the engine loads from: an address with %{package} for each package's name " \
                                     "and %{version} for its version; \"%{package}\" loads the bare names a host pins."

      renders_one :floating_menu,
                  doc: "The menu beside the caret on an empty line: nodes: the block types it sets, icons only " \
                       "(heading_1, bullet_list, quote, code, table by default).",
                  renders: lambda { |nodes: FLOATING_NODES|
                    @floating_nodes = Array(nodes).map(&:to_sym) & NODES.keys
                    nil
                  }
      renders_one :bubble_menu,
                  doc: "The menu over a selection: nodes: the Text selector's block types, formats: the Format " \
                       "selector's marks, link: (true) and clear_formatting: (true).",
                  renders: lambda { |nodes: TEXT_NODES, formats: FORMATS.keys, link: true, clear_formatting: true|
                    @bubble = { nodes: Array(nodes).map(&:to_sym) & (NODES.keys - [ :table ]),
                                formats: Array(formats).map(&:to_sym) & FORMATS.keys, link:, clear_formatting: }
                    nil
                  }
      renders_one :count,
                  doc: "The count pill at the bottom right: kind: :words or :characters; the block is its label.",
                  renders: lambda { |kind: :words, &block|
                    @count_kind = COUNTS.include?(kind.to_sym) ? kind.to_sym : :words
                    @count_label = block
                    nil
                  }

      validates :post_as, inclusion: { in: POSTS }

      part "kibo-ui-editor", "The root: the document, the menus, the count and the hidden field",
           states: { "data-ready" => "the engine is mounted (the controller sets it)" }
      part "kibo-ui-editor-content", "The wrapper the menus are placed in"
      part "kibo-ui-editor-document", "The editable document, role=textbox"
      part "kibo-ui-editor-floating-menu", "The floating menu's buttons"
      part "kibo-ui-editor-bubble-menu", "The bubble menu: the selectors, the link and clear formatting"
      part "kibo-ui-editor-slash-menu", "The slash command menu, a Command list"
      part "kibo-ui-editor-link-form", "The link popover's field and buttons"
      part "kibo-ui-editor-count", "The count pill"
      part "kibo-ui-editor-count-value", "The number in the count pill"
      part "kibo-ui-editor-value", "The hidden field holding the document"

      # The root: the document, the menus, the count and the hidden field.
      # @api private
      def call
        content
        parts = [ document_part, floating_part, bubble_part, slash_part, count_part, value_input ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # The root carries the id its parts' ids start with.
      def root_attributes = super({ "id" => editor_id })

      # The stored document, read and drawn on the server.
      def document = @document ||= Document.new(value, placeholder:, task_label: say(:task_item, text: "%{text}"))

      # @api private
      def json_content = document.json

      # @api private
      def node_classes = Document::CLASSES

      # @api private
      def post_as_name = post_as.to_s

      # @api private
      def count_kind_name = count? ? @count_kind.to_s : ""

      # @api private
      def editable? = editable

      private

      def editor_id = @editor_id ||= id.presence || poetry_instance_id("kibo-ui-editor")

      # The document in the element the engine takes over.
      def document_part
        attrs = { "id" => "#{editor_id}-document", "role" => "textbox",
                  "aria-multiline" => "true", "aria-label" => label.presence || say(:label), "tabindex" => "0",
                  "translate" => "no", "aria-readonly" => ("true" unless editable) }
        doc = element_tag(:div, document.to_html, **element_attributes(:document, attrs.compact))
        element_tag(:div, doc, **element_attributes(:content))
      end

      # A block type's button: its glyph, its name unless icons only, and
      # a check while the selection is that type.
      def node_button(key, hide_name:, kind: "node")
        name = say(key == :code && kind == "mark" ? :code_mark : key)
        glyph = icon(kind == "mark" ? FORMATS[key] : NODES[key], "size-3 shrink-0 text-muted-foreground")
        check = element_tag(:span, icon(:check, "size-3 shrink-0 text-muted-foreground"),
                            "data-kibo-ui-editor-check": "", hidden: true, class: "inline-flex")
        parts = [ glyph, (element_tag(:span, name, class: "flex-1 text-left") unless hide_name), check ].compact
        options = { variant: :ghost, size: :sm, class: hide_name ? "flex gap-4" : "flex w-full gap-4",
                    "aria-pressed": "false", "data-kibo-ui-editor-#{kind}": key.to_s }
        options[:label] = name if hide_name
        render(Poetry::Ui::Button::Component.new(**options)) { safe_join(parts) }
      end

      def icon(name, classes) = render(Poetry::Ui::Icon::Component.new(name:, class: classes))

      # --- the floating menu ---

      def floating_part
        return unless floating_menu?

        buttons = @floating_nodes.map { node_button(_1, hide_name: true) }
        element_tag(:div, safe_join(buttons), **element_attributes(:floating_menu, { "hidden" => true }))
      end

      # --- the bubble menu ---

      def bubble_part
        return unless bubble_menu?

        items = [
          (selector(:text, @bubble[:nodes].map { node_button(_1, hide_name: false) }) if @bubble[:nodes].any?),
          (selector(:format, @bubble[:formats].map { node_button(_1, hide_name: false, kind: "mark") }) if @bubble[:formats].any?),
          (link_selector if @bubble[:link]),
          (clear_button if @bubble[:clear_formatting])
        ].compact
        divider = render(Poetry::Ui::Separator::Component.new(orientation: :vertical))
        element_tag(:div, safe_join(items, divider), **element_attributes(:bubble_menu, { "hidden" => true }))
      end

      # A selector: a ghost trigger with its title and a chevron, opening a
      # popover of buttons.
      def selector(title, buttons)
        popover = Poetry::Ui::Popover::Component.new(align: :start, side_offset: 5, label: say(title), content_class: "w-48 gap-0 p-1")
        render(popover) do |panel|
          panel.with_trigger(variant: :ghost, size: :sm, class: "gap-2 rounded-none border-none",
                             "data-kibo-ui-editor-selector": title.to_s) do
            safe_join([ element_tag(:span, say(title), class: "whitespace-nowrap text-xs"), icon(:"chevron-down", "size-3") ])
          end
          safe_join(buttons)
        end
      end

      # The link selector: a popover with the address field, and a button
      # that applies it or, on a link, removes it.
      def link_selector
        popover = Poetry::Ui::Popover::Component.new(align: :start, side_offset: 10, modal: true, label: say(:link),
                                                     content_class: "w-60 p-0")
        render(popover) do |panel|
          panel.with_trigger(variant: :ghost, size: :sm, class: "gap-2 rounded-none border-none",
                             "data-kibo-ui-editor-selector": "link") do
            label = element_tag(:span, say(:link), class: "text-xs underline underline-offset-4 data-active:text-primary",
                                                   "data-kibo-ui-editor-link-label": "")
            safe_join([ icon(:"external-link", "size-3"), label ])
          end
          link_form
        end
      end

      def link_form
        field = element_tag(:input, type: "text", "aria-label": say(:link_url), placeholder: say(:link_placeholder),
                                    autocomplete: "off", class: "min-w-0 flex-1 bg-background p-1 text-sm outline-none",
                                    "data-kibo-ui-editor-link-field": "")
        apply = render(Poetry::Ui::Button::Component.new(variant: :secondary, size: :icon, class: "h-8", label: say(:apply_link),
                                                         "data-kibo-ui-editor-link": "apply")) { icon(:check, "size-3") }
        remove = render(Poetry::Ui::Button::Component.new(
                          variant: :outline, size: :icon, label: say(:remove_link), hidden: true, "data-kibo-ui-editor-link": "remove",
                          class: "flex h-8 items-center rounded-sm p-1 text-destructive transition-all hover:bg-destructive/10"
                        )) { icon(:trash, "size-3") }
        element_tag(:div, safe_join([ field, apply, remove ]), **element_attributes(:link_form))
      end

      def clear_button
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :sm, class: "flex gap-4", label: say(:clear_formatting),
                                                 "data-kibo-ui-editor-clear": "")) do
          icon(:"remove-formatting", "size-3 shrink-0 text-muted-foreground")
        end
      end

      # --- the slash menu ---

      # Every command as a Command item; the controller filters them by
      # what follows the "/".
      def slash_part
        command = Poetry::Ui::Command::Component.new(filter: false, list_label: say(:commands), "aria-label": say(:commands),
                                                     id: "#{editor_id}-slash", class: "border shadow")
        list = render(command) do |palette|
          palette.with_empty { element_tag(:p, say(:no_results)) }
          SLASH.each do |key, terms|
            palette.with_item(value: key.to_s, class: "flex items-center gap-3 pr-3",
                              "data-kibo-ui-editor-search": [ say(key), say(:"#{key}_description"), *terms ].join("\n")) do
              slash_row(key)
            end
          end
        end
        element_tag(:div, list, **element_attributes(:slash_menu, { "hidden" => true }))
      end

      def slash_row(key)
        glyph = element_tag(:div, icon(NODES[key], "size-4 text-muted-foreground"),
                            class: "flex size-9 shrink-0 items-center justify-center rounded border bg-secondary")
        words = element_tag(:div, safe_join([ element_tag(:span, say(key), class: "font-medium text-sm"),
                                              element_tag(:span, say(:"#{key}_description"), class: "text-muted-foreground text-xs") ]),
                            class: "flex flex-col")
        safe_join([ glyph, words ])
      end

      # --- the count and the field ---

      def count_part
        return unless count?

        label = @count_label ? capture(&@count_label) : nil
        number = @count_kind == :characters ? document.characters : document.words
        value = element_tag(:span, number.to_s, **element_attributes(:count_value))
        element_tag(:div, safe_join([ label, value ].compact), **element_attributes(:count))
      end

      def value_input
        return if name.blank?

        stored = if post_as.to_sym == :html then document.html || document.to_html.to_str
        else document.json ? document.json.to_json : ""
        end
        element_tag(:input, **element_attributes(:value, { "type" => "hidden", "name" => name, "value" => stored }))
      end

      def say(key, **values)
        t("community.kibo_ui_editor.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
