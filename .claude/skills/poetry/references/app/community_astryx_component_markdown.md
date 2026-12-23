# community_astryx_component_markdown - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_markdown (`astryx_component_markdown`)

Class: Community::AstryxComponentMarkdown::Component - BEM block `community-astryx_component_markdown`.
- `autolink:` (symbol) - one of gfm - gfm links bare web and mail addresses in the text; unset leaves them as text.
- `citation_style:` (symbol) - one of label|number, default "label" - label (the source's title in a pill) or number (a numbered circle).
- `content_align:` (symbol) - one of start|center, default "start" - start or center: where narrower prose sits in a wider container.
- `content_width:` (any) - default 680 - The prose width: a number of pixels, a CSS length ("40rem", "60ch"), or false for none.
- `copied_label:` (string) - default "Copied" - The button's name for two seconds after a copy.
- `copy_failed_label:` (string) - default "Failed to copy value to clipboard." - The button's name for two seconds after the clipboard refuses the write.
- `copy_label:` (string) - default "Copy code" - The words of a fenced code block's Copy button and its tooltip.
- `density:` (symbol) - one of default|compact, default "default" - The space between blocks: default or compact.
- `display:` (symbol) - one of block|inline, default "block" - block (a div of blocks) or inline (a span of the inline marks, inside a sentence).
- `heading_level_start:` (integer) - default 1 - The level a # heading renders at (1 to 6); deeper headings follow, none past h6.
- `sources:` (any) - Citation sources keyed by id: { "id" => { title:, url:, icon: } }. [id] and 【id】 in the text naming one become citations.
- `streaming:` (boolean) - default false - The text is still being written: the last block's unfinished marks are closed, and new blocks fade in.
- `text:` (string) - The Markdown to render. Blank renders the empty container.
- PART `astryx-component-markdown` - The root: a div with role="document" (a span in the inline display) holding the blocks | states: data-display=block|inline (always); data-density=default|compact (always); data-content-align=start|center (always); data-content-width ("none" when content_width: is off); data-astryx-component-markdown-width (set with a content_width: other than 680, the name its <style> block is scoped to); data-streaming (set when streaming: is true)
- PART `astryx-component-markdown-code` - The block holding a fenced code block (poetry_code_block)
- PART `astryx-component-markdown-list` - The block holding a list (astryx_component_list)
- PART `astryx-component-markdown-table` - The block holding a table (astryx_component_table), its container padding reset
- PART `astryx-component-markdown-image-block` - The block holding an image on a line of its own
- PART `astryx-component-markdown-image` - An image, at most the width of its block, with the element radius
- PART `astryx-component-markdown-missing-image` - An image with no address, written as [alt]
- RULE: Pass the Markdown as text:; never html_safe, raw or a Markdown gem in the view. Markup in the text never reaches the page.
- RULE: density: :compact and heading_level_start: 3 for a reply inside a chat or a card, so its # headings sit under the page's own.
- RULE: sources: is a Hash keyed by the ids the text cites as [id] or 【id】, each { title:, url:, icon: }; a citation is numbered in the order it first appears.
- RULE: While a reply streams, re-render it with the longer text and streaming: true (through a Turbo morph, so only new blocks fade in); render the finished reply without it.
- RULE: content_width: holds prose to a width (680px by default, a number of pixels or a CSS length, false for none); tables and code take the whole width.
- RULE: display: :inline renders the text's inline marks in a span inside a sentence; blocks need display: :block.
