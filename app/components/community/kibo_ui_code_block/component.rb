# frozen_string_literal: true

module Community
  module KiboUiCodeBlock
    # Code in one or more files under a header: the shown file's name with
    # its logo, a language Select that switches between the files, and a
    # Copy button for the shown file's code (a check for two seconds after
    # a copy). Lines are numbered; notation comments in the code
    # (`// [!code highlight]`, `// [!code ++]`, `// [!code --]`) tint their
    # lines and are left out of what is shown and copied. Without the header
    # it is the shown file's code alone.
    #
    # Each file is Poetry's CodeBlock, highlighted on the server (rouge),
    # every file rendered and all but the shown one hidden; the switch is
    # Poetry's Select. The controller shows the chosen file and copies its
    # code.
    #
    # Adapted from Kibo UI's code-block (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The React version
    # composes context-driven parts (header, files, select, copy button,
    # body, items); this one renders them from data: on the server.
    #
    # @example Two files, switched by language
    #   <%= kibo_ui_code_block(data: [
    #         { language: "jsx", filename: "MyComponent.jsx", code: jsx_source },
    #         { language: "tsx", filename: "MyComponent.tsx", code: tsx_source }
    #       ]) %>
    # @example The code alone, unnumbered
    #   <%= kibo_ui_code_block(data: [ { language: "ruby", filename: "app.rb", code: source } ],
    #                          header: false, line_numbers: false) %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_code_block

      # One file: its language (the key the Select switches by), its name,
      # its code read for notation, and an optional Poetry icon name.
      Entry = Data.define(:language, :filename, :code, :icon)

      AGENT_RULES = [
        "data: is an array of { language:, filename:, code: } hashes; language: is the file's key and must be unique.",
        "value: is the language of the file shown first (the first file's when blank); header: false drops the " \
        "header, the Select and Copy.",
        "Notation comments in code: ([!code highlight], [!code ++], [!code --]) tint their lines and are " \
        "stripped from the shown and copied text."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--kibo-ui-code-block" do
            register
            value :value, from: :shown_language
            value :timeout
            value :copied, from: :copied_message
            action :change, on: "poetry:select:change"
          end
        end
        on :filename do
          controller(:"community--kibo-ui-code-block") { target :filename }
        end
        on :item do
          controller(:"community--kibo-ui-code-block") { target :item }
        end
        on :copy do
          controller(:"community--kibo-ui-code-block") { action :copy, on: :click }
        end
      end

      option :data, ActiveModel::Type::Value.new, required: true,
                                                  doc: "The files: an array of { language:, filename:, code: } " \
                                                       "hashes (icon: a Poetry icon name in place of the logo)."
      option :value, :string, doc: "The language of the file shown; the first file's when blank or unknown."
      option :header, :boolean, default: true, doc: "Renders the header: the file name, the language Select and Copy."
      option :line_numbers, :boolean, default: true, doc: "Numbers the lines."
      option :syntax_highlighting, :boolean, default: true, doc: "Colours the code; false renders it plain."
      option :timeout, :integer, default: 2000, doc: "How long Copy shows its check after a copy, in milliseconds."

      validates :timeout, numericality: { greater_than_or_equal_to: 0 }
      validate :languages_unique

      part "kibo-ui-code-block", "The frame round the header and the code",
           states: { "data-copied" => "from a copy until timeout: has passed: Copy shows a check" }
      part "kibo-ui-code-block-header", "The row holding the file name, the language Select and Copy"
      part "kibo-ui-code-block-files", "The header's file name row"
      part "kibo-ui-code-block-filename", "A file's name and logo; only the shown file's is visible"
      part "kibo-ui-code-block-copy", "Copy, a ghost icon button that copies the shown file's code"
      part "kibo-ui-code-block-body", "The files' code blocks"
      part "kibo-ui-code-block-item", "One file's code (Poetry's CodeBlock); only the shown file's is visible"

      # The files, read for notation.
      #
      # @return [Array<Entry>]
      def files
        @files ||= Array(data).map do |entry|
          entry = entry.to_h.transform_keys(&:to_s)
          Entry.new(language: entry["language"].to_s, filename: entry["filename"].to_s,
                   code: Notation.read(entry["code"]), icon: entry["icon"].presence)
        end
      end

      # Nothing renders without a file.
      def render? = files.any?

      private

      # The shown file's language: value: when a file has it, else the first file's.
      def shown_language
        @shown_language ||= files.find { |file| file.language == value.to_s }&.language || files.first.language
      end

      def shown?(file) = file.language == shown_language

      # The Select switches by language, so each file needs its own.
      def languages_unique
        repeated = files.map(&:language).tally.find { |_language, times| times > 1 }&.first
        errors.add(:data, "has two files with language #{repeated.inspect}: each file's language: must be unique") if repeated
      end

      def filename_attributes(file)
        { "data-slot" => "kibo-ui-code-block-filename", "data-value" => file.language, "class" => css(:filename),
          "hidden" => !shown?(file) }.merge(stimulus_attributes_for(:filename))
      end

      def item_attributes(file)
        { "data-slot" => "kibo-ui-code-block-item", "data-value" => file.language,
          "hidden" => !shown?(file) }.merge(stimulus_attributes_for(:item))
      end

      # One file's code: Poetry's CodeBlock, the notation's tints as its
      # highlighted and diff lines.
      def block(file)
        notation = file.code
        render Poetry::Ui::CodeBlock::Component.new(
          code: notation.diff? ? notation.diff_code : notation.code, diff: notation.diff?,
          highlight_lines: notation.highlight_lines, language: syntax_highlighting ? file.language : "text",
          line_numbers:, copy: false, label: file.filename.presence || file.language,
          class: css(:block), content_class: css(:content)
        )
      end

      # The logo for the file's name: its icon: when given, else the first
      # pattern of the original's map that the name matches.
      def file_icon(file)
        if file.icon
          render Poetry::Ui::Icon::Component.new(name: file.icon, class: css(:file_icon))
        elsif (path = FilenameIcons.path_for(file.filename))
          tag.svg(tag.path(d: path), viewBox: "0 0 24 24", fill: "currentColor", class: css(:file_icon),
                                     "aria-hidden": "true")
        end
      end

      def language_select
        render(Poetry::Ui::Select::Component.new(value: shown_language, align: :center, "aria-label": language_label,
                                                 trigger_class: css(:select_trigger))) do |select|
          files.each { |file| select.with_item(value: file.language) { file.language } }
        end
      end

      def copy_button
        render(Poetry::Ui::Button::Component.new({ variant: :ghost, size: :icon, label: copy_label, class: css(:copy),
                                                   "data-slot" => "kibo-ui-code-block-copy" }
                                                   .merge(stimulus_attributes_for(:copy)))) do
          safe_join([ render(Poetry::Ui::Icon::Component.new(name: :copy, class: css(:copy_icon))),
                      render(Poetry::Ui::Icon::Component.new(name: :check, class: css(:check_icon))) ])
        end
      end

      def language_label = t("community.kibo_ui_code_block.language", default: "Language")
      def copy_label = t("community.kibo_ui_code_block.copy", default: "Copy")
      def copied_message = t("community.kibo_ui_code_block.copied", default: "Copied")
    end
  end
end
