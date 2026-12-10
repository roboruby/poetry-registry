# frozen_string_literal: true

module Community
  module CultUiCodeBlock
    # Code in a rounded frame with a Copy button floating in its corner, or
    # several blocks under a row of small tabs (one command or file each,
    # such as an install line per package manager). On a tab change the
    # underline springs to the chosen tab and its code slides in from that
    # side; Copy writes the shown code to the clipboard and reads Copied
    # for two seconds. One block has no tab bar.
    #
    # Each block is Poetry's CodeBlock, inside Poetry's Tabs when there are
    # several: highlighted on the server where the host bundles rouge,
    # plain text otherwise; the tabs take the arrow keys.
    #
    # Adapted from cult-ui's code-block (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example An install line per package manager
    #   <%= cult_ui_code_block(label: "Package manager", tabs: [
    #         { label: "npm", code: "npm install @acme/ui", language: "bash" },
    #         { label: "yarn", code: "yarn add @acme/ui", language: "bash" }
    #       ]) %>
    # @example A single block
    #   <%= cult_ui_code_block(code: snippet, language: "ruby") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_code_block

      # One block: its tab's label, its code and the lexer it is highlighted with.
      Entry = Data.define(:label, :code, :language)

      AGENT_RULES = [
        "tabs: takes hashes of label:, code: and language:; two or more draw the tab bar, one draws a plain block.",
        "code: and language: draw a single block with no tab bar; tabs: wins when both are given.",
        "label: names the tab list (or the single block's code region) for assistive technology."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-code-block" do
            register
            action :change, on: "poetry:tabs:change"
            action :copied, on: "poetry:clipboard-text:copied"
            action :settle, on: :animationend
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :tabs, ActiveModel::Type::Value.new,
             doc: "The blocks, each a hash of label:, code: and language: (bash when blank); two or more draw the tab bar."
      option :code, :string, doc: "The code of a single block, when tabs: is not given."
      option :language, :string, default: "bash", doc: "The single block's language (the lexer rouge highlights it with)."
      option :label, :string, doc: "The tab list's accessible name, or the single block's code region's."

      part "cult-ui-code-block", "The frame: a rounded border round the tab bar and the code",
           states: {
             "data-copied" => "for two seconds after a copy: the button reads Copied and shows a check",
             "data-direction" => { condition: "from a tab change until the code has slid in", values: %w[forward backward] }
           }
      part "cult-ui-code-block-copy", "The Copy button floating in a block's top right corner"
      part "cult-ui-code-block-copy-text", "The button's Copy, shown at rest"
      part "cult-ui-code-block-copied-text", "The button's Copied, shown after a copy"

      # The blocks, from tabs: or else code: and language:.
      #
      # @return [Array<Entry>]
      def entries
        @entries ||= if Array(tabs).any?
          Array(tabs).map do |tab|
            tab = tab.to_h.transform_keys(&:to_s)
            Entry.new(label: tab["label"].to_s, code: tab["code"].to_s, language: tab["language"].presence || "bash")
          end
        elsif code.present?
          [ Entry.new(label: language, code: code, language: language) ]
        else
          []
        end
      end

      # Nothing renders without code, as the original renders nothing.
      def render? = entries.any?

      private

      def tabbed? = entries.size > 1

      # One block: Poetry's CodeBlock with the item's Copy button in its corner.
      def block(entry)
        name = tabbed? ? entry.label : label
        render(Poetry::Ui::CodeBlock::Component.new(code: entry.code, language: entry.language, label: name.presence,
                                                     copy: false, content_class: css(:content),
                                                     class: class_names(css(:block), css(tabbed? ? :block_tabbed : :block_single)))) do |code_block|
          code_block.with_actions { render(copy_button(entry)) { copy_content } }
        end
      end

      def copy_button(entry)
        Poetry::Ui::Button::Component.new({ variant: :ghost, size: :xs, label: copy_name, class: css(:copy),
                                            "data-slot" => "cult-ui-code-block-copy" }.merge(clipboard_attributes(entry)))
      end

      # Poetry's clipboard controller on the button, with the block's code as its text.
      def clipboard_attributes(entry)
        stimulus_attributes(:clipboard_text) do |clipboard|
          clipboard.register_controller
          clipboard.with_value(:text, entry.code)
          clipboard.with_value(:message, copied_message)
          clipboard.with_action(:copy, on: :click)
        end
      end

      def copy_content
        safe_join([
          tag.span(safe_join([ render(Poetry::Ui::Icon::Component.new(name: :copy, class: css(:copy_icon))),
                               render(Poetry::Ui::Icon::Component.new(name: :check, class: css(:check_icon))) ]),
                   class: css(:icons)),
          tag.span(copy_text, class: css(:copy_text), data: { slot: "cult-ui-code-block-copy-text" }),
          tag.span(copied_text, class: css(:copied_text), data: { slot: "cult-ui-code-block-copied-text" })
        ])
      end

      def copy_name = t("community.cult_ui_code_block.copy_code", default: "Copy code")
      def copy_text = t("community.cult_ui_code_block.copy", default: "Copy")
      def copied_text = t("community.cult_ui_code_block.copied", default: "Copied")
      def copied_message = t("poetry.clipboard_text.copied", default: "Copied")
    end
  end
end
