# frozen_string_literal: true

module Community
  module ToolUiCodeBlock
    # A code snippet a tool returned, in a card: a header with the
    # language and the file name, the copy button, highlighted code with
    # line numbers and tinted lines, and past max_collapsed_lines: the
    # block opens collapsed to 200px with a "Show all N lines" toggle, or
    # whole with expanded: true, its toggle then reading Collapse.
    # The code itself is Poetry's CodeBlock (rouge on the server); this
    # component adds the header text and the collapse.
    #
    # Adapted from tool-ui's code-block (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A snippet an assistant wrote
    #   <%= tool_ui_code_block(code: result.code, language: "typescript", filename: "client.ts",
    #                          highlight_lines: [3, 4], max_collapsed_lines: 12) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_code_block

      LINE_NUMBERS = %w[visible hidden].freeze

      LANGUAGE_NAMES = {
        "typescript" => "TypeScript", "javascript" => "JavaScript", "python" => "Python", "tsx" => "TSX",
        "jsx" => "JSX", "json" => "JSON", "bash" => "Bash", "shell" => "Shell", "css" => "CSS", "html" => "HTML",
        "markdown" => "Markdown", "sql" => "SQL", "yaml" => "YAML", "go" => "Go", "rust" => "Rust",
        "ruby" => "Ruby", "text" => "Plain Text"
      }.freeze

      AGENT_RULES = [
        "code: is the snippet; language: a lexer name (typescript, python, ruby, ...); filename: shows beside it.",
        "max_collapsed_lines: opens a longer snippet collapsed with a Show all toggle; highlight_lines: are 1-based.",
        "expanded: true opens such a snippet whole, its toggle reading Collapse."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-code-block" do
            register
          end
        end
        on :toggle do
          controller :"community--tool-ui-code-block" do
            target :toggle
            action :toggle, on: :click
          end
        end
      end

      option :code, :string, required: true, doc: "The source text."
      option :language, :string, default: "text", doc: "The lexer name; its display name heads the block."
      option :line_numbers, :string, default: "visible", doc: "visible or hidden."
      option :filename, :string, doc: "The file name shown beside the language."
      option :highlight_lines, ActiveModel::Type::Value.new, doc: "1-based line numbers to tint."
      option :max_collapsed_lines, :integer, doc: "Past this many lines the block opens collapsed with a Show all toggle."
      option :expanded, :boolean, default: false,
                        doc: "Opens a block past max_collapsed_lines whole; its toggle reads Collapse and still collapses it."

      validates :line_numbers, inclusion: { in: LINE_NUMBERS }

      part "tool-ui-code-block", "The root; data-collapsed is true or false when the block can collapse"
      part "tool-ui-code-block-language", "The language's display name in the header"
      part "tool-ui-code-block-filename", "The file name in the header"
      part "tool-ui-code-block-toggle", "Show all N lines / Collapse, below the code"

      def root_attributes
        super("data-collapsed" => (collapsible? ? (!expanded).to_s : nil))
      end

      private

      def language_name = LANGUAGE_NAMES.fetch(language.to_s.downcase) { language.to_s.upcase }

      def line_count = code.to_s.split("\n", -1).length

      def collapsible? = max_collapsed_lines.to_i.positive? && line_count > max_collapsed_lines

      def content_class = (css(:content) if collapsible?)

      def toggle_attributes
        { variant: :ghost, class: css(:toggle), "data-slot" => "tool-ui-code-block-toggle", "aria-expanded" => expanded.to_s }
          .merge(stimulus_attributes_for(:toggle))
      end
    end
  end
end
