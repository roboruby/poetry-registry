# frozen_string_literal: true

module Community
  module ReuiCodeBlock
    # A block of code, highlighted on the server, in a bordered card. The
    # block yields itself and its parts, each rendered where it is written:
    # header (a row over the code) holding title, language and copy_button
    # or download_button; a copy or download button outside a header is
    # pinned over the code's corner and shows on hover or focus;
    # code_content places the code surface (inside a scroll area, after
    # chrome); line_actions draws its block's markup on the line under the
    # pointer or the keyboard. Without code_content the surface follows the
    # block's parts.
    #
    # Lines can be numbered, highlighted, marked added or removed, given a
    # diagnostic level (error, warning, info), focused (the rest dim until
    # the block is hovered), and their words marked. foldable: true folds
    # regions by indentation from a toggle in the gutter (nested folds keep
    # their own state); selectable: true makes the lines a listbox a click,
    # Shift-click or the arrows select. streaming: true shows a caret on the
    # last line and marks the block busy.
    #
    # Highlighting is Poetry's CodeBlock seam (rouge when the host bundles
    # it) and its syntax palette; markdown_fences, parse_unified_diff and
    # ansi_to_lines (class methods) make lines from a chat reply, a git
    # patch and terminal output.
    #
    # Adapted from ReUI's code-block and code-block-highlight (MIT,
    # Copyright (c) 2025 Keenthemes Inc), https://github.com/keenthemes/reui.
    # The React parts are the yielded block's methods (CodeBlockContent is
    # code_content, as content is the block); the render prop of
    # CodeBlockLineActions is a block called for each line on the server.
    #
    # @example A header with the file name, its language and Copy
    #   <%= reui_code_block(code: source, language: "typescript", show_line_numbers: true) do |block| %>
    #     <%= block.header do %>
    #       <%= block.title { "use-totals.ts" } %>
    #       <%= block.language_label %>
    #       <%= block.copy_button(class: "ml-auto") %>
    #     <% end %>
    #   <% end %>
    # @example A patch, one block per file, each with Download
    #   <% Community::ReuiCodeBlock::Component.parse_unified_diff(patch).each do |file| %>
    #     <%= reui_code_block(lines: file.lines, show_line_numbers: true, label: "Patch for #{file.file}") do |block| %>
    #       <%= block.header do %>
    #         <%= block.title { file.file } %>
    #         <%= block.download_button(filename: "#{File.basename(file.file)}.patch", class: "ml-auto") %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :reui_code_block

      IDENTIFIER = :"community--reui-code-block"
      VARIANTS = %i[default ghost].freeze
      POSITIONS = %i[auto pinned inline].freeze
      SIDES = %i[end gutter].freeze

      AGENT_RULES = [
        "reui_code_block(code:, language:) is a whole block; the block yields parts: block.header with " \
        "block.title, block.language and block.copy_button inside it; a copy_button outside a header is pinned " \
        "over the code.",
        "Mark lines with highlighted_lines:, diff: { added:, removed: }, line_levels: { error:, warning:, info: } " \
        "and focused_lines: (specs like [2, 3] or \"2-4,7\", source numbered); highlighted_words: marks words.",
        "A patch is Component.parse_unified_diff(patch): one file per entry, its lines: into a block; a chat " \
        "reply is Component.markdown_fences(text): prose and code parts.",
        "block.line_actions { |line| ... } draws on the line under the pointer or keyboard; line.number, " \
        "line.text and line.state (highlighted, diff, level, focused) say which. Return nil for no actions.",
        "Give the block an id: and drive it from buttons with command: (\"--fold-all\", \"--unfold-all\", " \
        "\"--replay\", \"--reference\", \"--replace\") and commandfor: that id."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :selected, from: :selected_list
            value :folded, from: :folded_list
            value :complete, from: :complete_text
            action :command, on: :command
          end
        end
        on :viewport do
          controller(IDENTIFIER) { target :viewport }
        end
        on :pre do
          controller IDENTIFIER do
            target :pre
            action :hover, on: :pointerover
            action :leave, on: :pointerleave
            action :enter, on: :focusin
            action :press, on: :mousedown
            action :pick, on: :click
            action :navigate, on: :keydown
          end
        end
        on(:status) { controller(IDENTIFIER) { target :status } }
        on(:caret) { controller(IDENTIFIER) { target :caret } }
        on(:copy) { controller(IDENTIFIER) { action :copy, on: :click } }
        on(:download) { controller(IDENTIFIER) { action :download, on: :click } }
      end

      option :code, :string, doc: "The source to show. Unknown languages and highlight: false show it plain."
      option :language, :string, doc: "The grammar (typescript, tsx, ruby, python, ... and the original's aliases)."
      option :lines, ActiveModel::Type::Value.new,
             doc: "Lines made elsewhere (parse_unified_diff, ansi_to_lines, or hashes of text:, number:, gutter: " \
                  "and state), shown as given in place of code:."
      option :highlight, :boolean, default: true, doc: "false shows the code plain."
      option :show_line_numbers, :boolean, default: false, doc: "Numbers the lines in a sticky gutter."
      option :start_line, :integer, default: 1, doc: "The first line's number; line specs stay source numbered."
      option :wrap, :boolean, default: false, doc: "Wraps long lines instead of scrolling sideways."
      style :variant, default: :default, required: true, variants: VARIANTS,
                      doc: "default is the bordered card; ghost has no border and no fill, for a block inside " \
                           "something that frames it."
      option :label, :string, doc: "The code region's accessible name; \"<language> code\" or \"Code\" when blank."
      option :highlighted_lines, ActiveModel::Type::Value.new, doc: "Source lines to mark, [2, 3] or \"2-4,7\"."
      option :highlighted_words, ActiveModel::Type::Value.new,
             doc: "Words to mark: strings, or { word:, lines: } to mark a word on some lines only."
      option :focused_lines, ActiveModel::Type::Value.new,
             doc: "Lines kept sharp; the others dim until the block is hovered."
      option :diff, ActiveModel::Type::Value.new, doc: "{ added:, removed: } line specs."
      option :line_levels, ActiveModel::Type::Value.new, doc: "{ error:, warning:, info: } line specs."
      option :notation, :boolean, default: false,
                                  doc: "Reads [!code highlight], [!code ++], [!code --], [!code focus], " \
                                       "[!code error], [!code warning] and [!code word:X] comments into line " \
                                       "state and takes them out of the code."
      option :streaming, :boolean, default: false,
                                   doc: "The code is still arriving: a caret after the last line, the region busy."
      option :complete_announcement, :string,
             doc: "Read to a screen reader when a stream ends; \"Code generation complete, N lines.\" when blank."
      option :selectable, :boolean, default: false,
                                    doc: "The lines are a listbox: click, Shift-click and the arrows select them."
      option :selected_lines, ActiveModel::Type::Value.new, doc: "Source lines selected at first."
      option :foldable, :boolean, default: false,
                                  doc: "A toggle in the gutter folds each region found by indentation."
      option :fold_regions, ActiveModel::Type::Value.new,
             doc: "Regions in place of indentation's: [{ start:, end: }] or ranges, source numbered."
      option :folded, ActiveModel::Type::Value.new, doc: "The regions folded at first, by their start line."

      validates :start_line, numericality: { only_integer: true, greater_than_or_equal_to: 1 }
      validate :given_source

      part "reui-code-block", "The block: a card (or nothing, ghost) round its header and code (group/reui-code-block)",
           states: {
             "data-variant" => { condition: "always - variant:", values: VARIANTS.map(&:to_s) },
             "data-has-header" => "a header is written",
             "data-has-diff" => "a line is added or removed",
             "data-foldable" => "foldable:",
             "data-gutter-channel" => "foldable: (the gutter keeps room for the toggles)",
             "data-streaming" => "streaming:, or while a replay runs"
           }
      part "reui-code-block-header", "block.header: the row over the code"
      part "reui-code-block-title", "block.title: the file name, mono and muted"
      part "reui-code-block-language", "block.language: the language in a small chip",
           states: { "data-unsupported" => "the language is not one the block knows" }
      part "reui-code-block-copy", "block.copy_button: Poetry's Button, copying the code",
           states: { "data-position" => { condition: "always", values: %w[pinned inline] },
                     "data-copied" => "for timeout: after a copy",
                     "data-copy-failed" => "for two seconds after a refused write" }
      part "reui-code-block-download", "block.download_button: Poetry's Button as a link that saves the code",
           states: { "data-position" => { condition: "always", values: %w[pinned inline] } }
      part "reui-code-block-content", "The code surface, where code_content is written or after the parts"
      part "reui-code-block-status", "A polite status that says when a stream ends"
      part "reui-code-block-viewport", "The scroll region (role=region, named, a tab stop unless the lines are selectable)"
      part "reui-code-block-pre", "The pre holding the lines; a listbox when selectable",
           states: { "data-code-line-numbers" => "show_line_numbers:", "data-wrap" => "wrap:",
                     "data-selectable" => "selectable:" }
      part "reui-code-block-code", "The code element; the syntax palette reads here"
      part "reui-code-block-line", "One line; its number is drawn from data-code-line or data-gutter",
           states: { "data-code-line" => "always - the displayed number", "data-gutter" => "a gutter label",
                     "data-highlighted" => "marked", "data-diff" => { condition: "added or removed", values: %w[add remove] },
                     "data-level" => { condition: "a diagnostic", values: %w[error warning info] },
                     "data-focused" => "kept sharp", "data-blurred" => "dimmed by focus",
                     "data-selected" => "selected", "data-active" => "under the pointer or the keyboard",
                     "data-folded" => "its region is folded", "data-unstreamed" => "not yet replayed" }
      part "reui-code-block-line-content", "The line's text, its fold marker and the caret"
      part "reui-code-block-line-text", "The line's highlighted text, what Copy reads"
      part "reui-code-block-word", "A marked word"
      part "reui-code-block-fold-toggle", "The gutter toggle of a fold region",
           states: { "data-state" => { condition: "always", values: %w[folded unfolded] } }
      part "reui-code-block-fold-marker", "\"... N lines\" after a folded line; unfolds it"
      part "reui-code-block-caret", "The underline caret after the last line while streaming"
      part "reui-code-block-line-actions", "line_actions: the line's own actions, shown while it is active",
           states: { "data-side" => { condition: "always", values: SIDES.map(&:to_s) } }

      class << self
        # Prose and fenced code from a markdown string; an unclosed fence is
        # code with open: true.
        #
        # @return [Array<Highlight::MarkdownPart>]
        def markdown_fences(markdown) = Highlight.markdown_fences(markdown)

        # A unified patch as one file per entry: file, lines, added,
        # removed and hunks.
        #
        # @return [Array<Highlight::PatchFile>]
        def parse_unified_diff(patch) = Highlight.parse_unified_diff(patch)

        # Terminal output with SGR colours as lines for lines:.
        #
        # @return [Array<Highlight::Line>]
        def ansi_to_lines(text, start_line: 1) = Highlight.ansi_to_lines(text, start_line:)

        # Source line numbers from [2, 3] or "2-4,7".
        #
        # @return [Set<Integer>]
        def parse_line_spec(spec) = Highlight.parse_line_spec(spec)

        # The code without its [!code ...] comments.
        #
        # @return [String]
        def strip_notation_comments(code) = Highlight.strip_notation_comments(code)
      end

      # The block: the parts its block wrote, and the code surface where
      # code_content was written or after them.
      # @api private
      def call
        chrome = content.to_s
        body = if @surface_placeholder && chrome.include?(@surface_placeholder)
                 before, after = chrome.to_str.split(@surface_placeholder, 2)
                 safe_join([ before.html_safe, surface(scroll: false), after.html_safe ]) # rubocop:disable Rails/OutputSafety -- the block's own rendered markup, split at the surface
        else
                 safe_join([ chrome.html_safe, surface(scroll: true) ]) # rubocop:disable Rails/OutputSafety -- the block's own rendered markup
        end
        element_tag(:div, body, **root_attributes)
      end

      # The root: its variant and what the parts and lines say about it.
      def root_attributes
        own = { "data-variant" => variant.to_s }
        own["data-has-header"] = "" if @has_header
        own["data-has-diff"] = "" if drawn_lines.any?(&:diff)
        own["data-foldable"] = "" if foldable
        own["data-gutter-channel"] = "" if foldable
        own["data-streaming"] = "" if streaming
        super(own)
      end

      # The row over the code. A copy or download button inside it sits in
      # the row.
      #
      # @param attributes [Hash] the div's own; class: merges after its own
      # @return [ActiveSupport::SafeBuffer]
      def header(**attributes, &block)
        @has_header = true
        @in_header = true
        inner = block ? helpers.capture(&block) : ""
        element_tag(:div, inner, **part_attributes(:header, {}, attributes))
      ensure
        @in_header = false
      end

      # The file name or label, mono and muted.
      def title(**attributes, &)
        part_tag(:div, :title, {}, attributes, &)
      end

      # The language as a small chip: the block's content, else the
      # language the block resolved, else language: as given.
      #
      # @return [ActiveSupport::SafeBuffer, nil] nothing without a language
      def language_label(**attributes, &block)
        text = block ? helpers.capture(&block) : (resolved_language || language)
        return nil if text.blank?

        own = {}
        own["data-unsupported"] = "" unless resolved_language
        element_tag(:span, text, **part_attributes(:language, own, attributes))
      end

      # Copy: Poetry's Button that writes the code (value: in its place)
      # without notation comments, and shows a check for timeout:
      # milliseconds. In a header it sits in the row as an icon-sm button;
      # elsewhere it is pinned over the code's corner as an icon button and
      # shows on hover or focus (always_visible: true keeps it shown).
      #
      # @return [ActiveSupport::SafeBuffer]
      def copy_button(value: nil, timeout: 2000, labels: {}, position: :auto, always_visible: false,
                      variant: :ghost, size: nil, **attributes, &block)
        labels = labels.to_h.transform_keys(&:to_sym)
        copy_label = labels[:copy] || t("community.reui_code_block.copy", default: "Copy code")
        copied_label = labels[:copied] || t("community.reui_code_block.copied", default: "Copied")
        place = placement(position)
        own = { "data-slot" => "reui-code-block-copy", "data-position" => place.to_s, "aria-label" => copy_label,
                "data-label-copy" => copy_label, "data-label-copied" => copied_label, "data-timeout" => timeout.to_i.to_s }
        own["data-value"] = value.to_s unless value.nil?
        inner = block ? helpers.capture(&block) : copy_icons
        action_button(:copy, inner, own, attributes, place:, always_visible:, variant:, size:)
      end

      # Download: Poetry's Button as a link that saves the code (value: in
      # its place) without notation comments as filename: (code.<ext> from
      # the language when blank). Placed as copy_button is.
      #
      # @return [ActiveSupport::SafeBuffer]
      def download_button(value: nil, filename: nil, position: :auto, always_visible: false, label: nil,
                          variant: :ghost, size: nil, **attributes, &block)
        name = filename.presence || "code.#{Highlight::EXTENSIONS.fetch(resolved_language.to_s, "txt")}"
        payload = Highlight.strip_notation_comments(value.nil? ? source_text : value.to_s)
        place = placement(position)
        own = { "data-slot" => "reui-code-block-download", "data-position" => place.to_s,
                "aria-label" => label || t("community.reui_code_block.download", default: "Download code"),
                "href" => "data:text/plain;charset=utf-8,#{ERB::Util.url_encode(payload)}", "download" => name }
        inner = block ? helpers.capture(&block) : download_icon
        action_button(:download, inner, own, attributes, place:, always_visible:, variant:, size:)
      end

      # Places the code surface here, with no scroller of its own: written
      # inside poetry_scroll_area, the area scrolls it.
      #
      # @param attributes [Hash] the viewport's own; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] a marker the block replaces with the surface
      def code_content(**attributes)
        @content_attributes = attributes
        @surface_placeholder ||= "<!--#{poetry_instance_id("reui-code-block")}-surface-->"
        @surface_placeholder.html_safe # rubocop:disable Rails/OutputSafety -- a comment the block replaces
      end

      # The block's markup for each line, shown on the line under the
      # pointer or the keyboard. It is called with the line (number, text,
      # state); nil or blank draws nothing on that line. side: :end floats
      # the actions over the line's end, :gutter centres them on the code's
      # start edge, half over the numbers (a fold toggle's line falls back
      # to :end).
      #
      # @return [String] nothing; the lines draw the actions
      def line_actions(side: :end, &block)
        raise ArgumentError, "reui_code_block: line_actions side: takes #{SIDES.join(", ")}" unless SIDES.include?(side.to_sym)

        @line_actions = block
        @line_actions_side = side.to_sym
        ""
      end

      private

      def resolved_language = Highlight.resolve_language(language)

      def given_source
        errors.add(:code, "or lines: is required") if code.nil? && lines.nil?
      end

      # Every line, as given or as made from code:.
      def all_lines
        @all_lines ||= if lines
                         Highlight.coerce_lines(lines, start_line:)
        else
                         Highlight.lines_for(code.to_s, language: language, highlight:, start_line:,
                                             highlighted_lines:, highlighted_words:, focused_lines:, diff:,
                                             line_levels:, notation:, word_class: css(:word))
        end
      end
      alias drawn_lines all_lines

      # The text Copy and Download write by default.
      def source_text = all_lines.map(&:text).join("\n")

      def focus_mode? = @focus_mode ||= all_lines.any?(&:focused)

      # Fold regions by their source start line.
      def regions
        @regions ||= begin
          given = Array(fold_regions).filter_map do |region|
            region = region.to_h.transform_keys(&:to_sym) unless region.is_a?(Range)
            region.is_a?(Range) ? region : (region[:start].to_i..region[:end].to_i)
          end
          list = foldable ? (fold_regions ? given : Highlight.fold_regions(all_lines, start_line:)) : []
          list.reject { _1.end <= _1.begin }.to_h { [ _1.begin, _1 ] }
        end
      end

      def folded_starts = @folded_starts ||= Array(folded).map(&:to_i).select { regions.key?(_1) }.uniq.sort

      # Source lines a folded region hides.
      def hidden_lines
        @hidden_lines ||= folded_starts.flat_map { |start| ((start + 1)..regions[start].end).to_a }.to_set
      end

      def selected_set = @selected_set ||= Highlight.parse_line_spec(Array(selected_lines))

      def selected_list = selectable ? selected_set.to_a.sort : []

      def folded_list = folded_starts

      def complete_text
        complete_announcement.presence ||
          t("community.reui_code_block.complete", default: "Code generation complete, %{count} lines.",
                                                  count: all_lines.size)
      end

      def region_label
        label.presence || (language.present? ? "#{language} code" : t("community.reui_code_block.label", default: "Code"))
      end

      def stem = @stem ||= poetry_instance_id("reui-code-block")

      def source_number(line) = line.number - start_line + 1

      def placement(position)
        position = position.to_sym
        raise ArgumentError, "reui_code_block: position: takes #{POSITIONS.join(", ")}" unless POSITIONS.include?(position)
        return position unless position == :auto

        @in_header ? :inline : :pinned
      end

      # A copy or download button: Poetry's Button with the part's slot,
      # sized for where it sits, pinned and revealed on hover outside a
      # header.
      def action_button(part, inner, own, attributes, place:, always_visible:, variant:, size:)
        attributes = attributes.transform_keys(&:to_s)
        given = attributes.delete("class")
        classes = classnames(css(:button), (css(:button_pinned) if place == :pinned),
                             (css(:button_reveal) if place == :pinned && !always_visible), given)
        size ||= place == :inline ? :"icon-sm" : :icon
        options = { variant: variant.to_sym, size: size.to_sym, class: classes, label: own.delete("aria-label") }
        options[:href] = own.delete("href") if own.key?("href")
        markup = own.merge(attributes).merge(stimulus_attributes_for(part))
        render(Poetry::Ui::Button::Component.new(**options, **markup.transform_keys(&:to_sym))) { inner }
      end

      def copy_icons
        safe_join([ render(Poetry::Ui::Icon::Component.new(name: :copy, class: css(:copy_icon))),
                    render(Poetry::Ui::Icon::Component.new(name: :check, class: css(:check_icon))) ])
      end

      # The original's own download glyph.
      def download_icon
        path = element_tag(:path, "", d: "M12 3v12m0 0 4-4m-4 4-4-4M4 17v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2")
        element_tag(:svg, path, "viewBox" => "0 0 24 24", "fill" => "none", "stroke" => "currentColor",
                                "stroke-width" => "2", "stroke-linecap" => "round", "stroke-linejoin" => "round",
                                "aria-hidden" => "true")
      end

      # -- the surface ---------------------------------------------------

      def surface(scroll:)
        status = element_tag(:span, "", **element_attributes(:status, { "role" => "status", "aria-live" => "polite" }))
        element_tag(:div, safe_join([ status, viewport(scroll:) ]),
                    **element_attributes(:content, { "class" => classnames(css(:content), (css(:content_scroll) if scroll)) }))
      end

      def viewport(scroll:)
        given = (@content_attributes || {}).transform_keys(&:to_s)
        classes = classnames(css(:viewport), (css(:viewport_scroll) if scroll), given.delete("class"))
        own = { "id" => "#{stem}-content", "class" => classes }
        # Composed into a scroll area, the area is the named tab stop.
        own.merge!("role" => "region", "aria-label" => region_label) if scroll
        own["tabindex"] = "0" if scroll && !selectable
        own["aria-busy"] = "true" if streaming
        element_tag(:div, pre, **element_attributes(:viewport, own.merge(given)))
      end

      def pre
        own = { "dir" => "ltr", "class" => pre_classes }
        own["data-code-line-numbers"] = "" if show_line_numbers
        own["data-wrap"] = "" if wrap
        if selectable
          own.merge!("role" => "listbox", "data-selectable" => "", "aria-multiselectable" => "true",
                     "aria-label" => t("community.reui_code_block.lines", default: "%{label} lines", label: region_label),
                     "tabindex" => "0")
        end
        code = element_tag(:code, safe_join(all_lines.map { line_markup(_1) }),
                           **element_attributes(:code, selectable ? { "role" => "presentation" } : {}))
        element_tag(:pre, code, **element_attributes(:pre, own))
      end

      def pre_classes
        digits = [ 2, (all_lines.last&.number || start_line).to_s.length, *all_lines.map { _1.gutter.to_s.length } ].max
        classnames(css(:pre), css(:"digits_#{digits.clamp(2, 12)}"), (css(:pre_numbered) if show_line_numbers),
                   (css(:pre_wrap) if wrap))
      end

      def line_markup(line)
        number = source_number(line)
        region = regions[number]
        folded_here = region && folded_starts.include?(number)
        own = { "data-code-line" => line.number.to_s, "id" => "#{stem}-L#{line.number}" }
        own["data-gutter"] = line.gutter if line.gutter
        own["data-highlighted"] = "" if line.highlighted
        own["data-diff"] = line.diff.to_s if line.diff
        own["data-level"] = line.level.to_s if line.level
        own["data-focused"] = "" if line.focused
        own["data-blurred"] = "" if focus_mode? && !line.focused
        own["data-folded"] = "" if folded_here
        own["hidden"] = true if hidden_lines.include?(number)
        if selectable
          selected = selected_set.include?(number)
          own["data-selected"] = "" if selected
          own.merge!("role" => "option", "aria-selected" => selected.to_s, "tabindex" => "-1")
          # A blank line still needs a name to be chosen by.
          if line.text.strip.empty?
            own["aria-label"] = t("community.reui_code_block.blank_line", default: "Blank line %{number}", number: line.number)
          end
        end
        children = [ (fold_toggle(region, folded_here) if region), actions_for(line, region),
                     line_content(line, region) ]
        element_tag(:span, safe_join(children.compact), **element_attributes(:line, own))
      end

      def line_content(line, region)
        text = element_tag(:span, line.html.presence || tag.br, **element_attributes(:line_text))
        marker = (fold_marker(region) if region)
        caret = (element_tag(:span, "", **element_attributes(:caret, { "aria-hidden" => "true" })) if line.equal?(all_lines.last))
        element_tag(:span, safe_join([ text, marker, caret ].compact), **element_attributes(:line_content))
      end

      def fold_toggle(region, folded_here)
        from = region.begin + start_line - 1
        to = region.end + start_line - 1
        fold = t("community.reui_code_block.fold", default: "Fold lines %{from} to %{to}", from:, to:)
        unfold = t("community.reui_code_block.unfold", default: "Unfold lines %{from} to %{to}", from:, to:)
        own = { "type" => "button", "data-state" => folded_here ? "folded" : "unfolded",
                "aria-expanded" => (!folded_here).to_s, "aria-label" => folded_here ? unfold : fold,
                "data-label-fold" => fold, "data-label-unfold" => unfold,
                "data-start" => region.begin.to_s, "data-end" => region.end.to_s }
        own["tabindex"] = "-1" if selectable
        icons = safe_join([ render(Poetry::Ui::Icon::Component.new(name: :"chevron-down", class: css(:fold_open_icon))),
                            render(Poetry::Ui::Icon::Component.new(name: :"chevron-right", class: css(:fold_closed_icon))) ])
        element_tag(:button, icons, **element_attributes(:fold_toggle, own))
      end

      def fold_marker(region)
        count = region.end - region.begin
        own = { "type" => "button", "data-start" => region.begin.to_s,
                "aria-label" => t("community.reui_code_block.unfold_hidden", default: "Unfold %{count} hidden lines", count:) }
        own["tabindex"] = "-1" if selectable
        element_tag(:button, "... #{count} lines", **element_attributes(:fold_marker, own))
      end

      def actions_for(line, region)
        return nil unless @line_actions

        markup = helpers.capture(line, &@line_actions)
        return nil if markup.blank?

        side = @line_actions_side == :gutter && region.nil? ? :gutter : :end
        own = { "data-side" => side.to_s,
                "class" => classnames(css(:line_actions), css(side == :gutter ? :line_actions_gutter : :line_actions_end)) }
        element_tag(:span, markup, **element_attributes(:line_actions, own))
      end

      # A part's tag with the block's markup.
      def part_tag(name, part, own, attributes, &block)
        inner = block ? helpers.capture(&block) : ""
        element_tag(name, inner, **part_attributes(part, own, attributes))
      end

      # A part's attributes: its slot and classes, the caller's classes
      # merged after its own, then the caller's other attributes.
      def part_attributes(part, own, attributes)
        attributes = attributes.transform_keys(&:to_s)
        given = attributes.delete("class")
        element_attributes(part, { "class" => classnames(css(part), given) }.merge(own).merge(attributes))
      end
    end
  end
end
