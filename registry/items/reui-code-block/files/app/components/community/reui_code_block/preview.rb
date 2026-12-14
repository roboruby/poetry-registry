# frozen_string_literal: true

module Community
  module ReuiCodeBlock
    class Preview < Poetry::Core::Preview::Base
      CODE = <<~TS.chomp
        export function useTotals(items: Item[]) {
          return useMemo(() => {
            const subtotal = items.reduce((sum, item) => sum + item.price, 0)
            const tax = Math.round(subtotal * 0.2)
            return { subtotal, tax, total: subtotal + tax }
          }, [items])
        }
      TS

      def default
        render_component(code: CODE, language: "typescript", show_line_numbers: true) do |block|
          block.header do
            safe_join([ block.title { "use-totals.ts" }, block.language_label, block.copy_button(class: "ml-auto") ])
          end
        end
      end

      def marked
        render_component(code: CODE, language: "typescript", show_line_numbers: true, highlighted_lines: [ 3 ],
                         highlighted_words: [ "useMemo" ], diff: { removed: [ 4 ], added: [ 5 ] },
                         line_levels: { warning: [ 6 ] })
      end

      def folding
        render_component(code: CODE, language: "typescript", show_line_numbers: true, foldable: true, folded: [ 2 ])
      end

      def selectable
        render_component(code: CODE, language: "typescript", show_line_numbers: true, selectable: true,
                         selected_lines: [ 3, 4 ])
      end
    end
  end
end
