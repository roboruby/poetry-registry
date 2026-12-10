# frozen_string_literal: true

module Community
  module AstryxComponentText
    # Text in the theme's type scale: a semantic type picks the size,
    # leading and weight (body, large, label, supporting, code, three
    # display sizes, or inherit), with a colour role, a weight, a display,
    # alignment, wrapping, a Capsize trim, strikethrough and tabular
    # numbers on top. max_lines: clamps it to that many lines with an
    # ellipsis; while the box really cuts it short, hovering it, or keyboard
    # focus on a link inside it, shows the full text in a tooltip.
    #
    # The look is the item's stylesheet, keyed on the astryx-component-text
    # class and the data attributes the element carries (data-type,
    # data-size, data-color, data-weight, data-display, data-max-lines,
    # data-word-break, data-text-wrap, data-justify, data-capsize,
    # data-strikethrough, data-tabular-numbers), so any element that carries
    # them takes it. The clamp is CSS; the controller only measures whether
    # the box cuts the text and opens Poetry's tooltip when it does.
    #
    # Adapted from Astryx's Text (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Text/Text.tsx,
    # text.stylex.ts, useTruncation.ts and TruncationTooltip.tsx at v0.7.22,
    # the type scale from packages/core/src/theme/tokens.stylex.ts. The
    # original's xstyle is the host's classes here.
    #
    # @example Supporting text under a field, and a file name clamped to one line
    #   <%= astryx_component_text(type: :supporting) { "Visible to your team" } %>
    #   <%= astryx_component_text(max_lines: 1, class: "min-w-0") { @file.name } %>
    class Component < Poetry::Core::Component
      helper :astryx_component_text

      requires_content "the text"

      TYPES = %i[body large label supporting code display_1 display_2 display_3 inherit].freeze
      SIZES = %i[4xs 3xs 2xs xsm sm base lg xl 2xl 3xl 4xl].freeze
      COLORS = %i[primary secondary disabled placeholder accent inherit].freeze
      WEIGHTS = %i[normal medium semibold bold].freeze
      DISPLAYS = %i[inline block].freeze
      WORD_BREAKS = %i[break_word break_all].freeze
      TEXT_WRAPS = %i[wrap nowrap balance pretty].freeze
      JUSTIFIES = %i[start center end].freeze
      # The elements it renders as, the original's list.
      TAGS = %i[span p div label h1 h2 h3].freeze
      # Where the full-text tooltip opens: the original's placements and
      # Poetry's side for each.
      TOOLTIP_SIDES = { above: :top, below: :bottom, start: :left, end: :right }.freeze
      # The most lines the stylesheet clamps to.
      MAX_LINES = 10
      # The tooltip's own trigger actions the controller answers instead:
      # it opens the tooltip only while the text is cut short.
      GATED = /\A(pointermove|focus|blur)->/

      AGENT_RULES = [
        "Pick a semantic type: (body, large, label, supporting, code, display_1-3) before size: or weight:; the type sets size, leading and weight.",
        "color: defaults to secondary for supporting and primary otherwise; accent is the theme's primary.",
        "max_lines: clamps with an ellipsis and shows the full text in a tooltip only when it is cut; give a clamped text in a flex row min-w-0.",
        "as: picks the element (span, p, div, label, h1-h3); a clamped text with its tooltip sits in a display: contents div, so never inside a <p>."
      ].freeze

      use_stimulus do
        on :clamp do
          controller :"community--astryx-component-text" do
            register
            action :pointer_move, on: :pointermove
            action :pointer_leave, on: :pointerleave
            action :focus_in, on: :focusin
            action :focus_out, on: :focusout
          end
        end
      end

      option :type, :symbol, default: :body, doc: "The semantic type: size, leading and weight from the type scale."
      option :size, :symbol, doc: "A size of the scale over the type's (4xs, 3xs, 2xs, xsm, sm, base, lg, xl, 2xl, 3xl, 4xl); leading and weight stay the type's."
      option :color, :symbol, doc: "The colour role (primary, secondary, disabled, placeholder, accent, inherit); secondary for supporting, primary otherwise."
      option :weight, :symbol, doc: "A weight over the type's: normal, medium, semibold, bold."
      option :display, :symbol, default: :inline, doc: "inline or block; block whenever max_lines or capsize is set."
      option :max_lines, :integer, default: 0, doc: "Clamps to this many lines (1 to 10) with an ellipsis; 0 never clamps."
      option :truncate_tooltip, ActiveModel::Type::Value.new, default: true,
                                                              doc: "The full-text tooltip of a clamped text: true (above), false (none), or :above, :below, :start, :end."
      option :word_break, :symbol, doc: "How a clamped text breaks a long word: break_word (the default) or break_all."
      option :text_wrap, :symbol, doc: "text-wrap: wrap, nowrap, balance or pretty."
      option :justify, :symbol, default: :start, doc: "Alignment: start, center or end."
      option :capsize, :boolean, default: false, doc: "Trims the box to the cap height and baseline (text-box-trim); renders a block."
      option :strikethrough, :boolean, default: false, doc: "Draws a line through the text."
      option :tabular_numbers, :boolean, default: false, doc: "Equal-width digits, for columns of numbers."
      option :as, :symbol, default: :span, doc: "The element: span, p, div, label, h1, h2 or h3."

      validates :type, inclusion: { in: TYPES }
      validates :size, inclusion: { in: SIZES }, allow_nil: true
      validates :color, inclusion: { in: COLORS }, allow_nil: true
      validates :weight, inclusion: { in: WEIGHTS }, allow_nil: true
      validates :display, inclusion: { in: DISPLAYS }
      validates :max_lines, inclusion: { in: 0..MAX_LINES }
      validates :word_break, inclusion: { in: WORD_BREAKS }, allow_nil: true
      validates :text_wrap, inclusion: { in: TEXT_WRAPS }, allow_nil: true
      validates :justify, inclusion: { in: JUSTIFIES }
      validates :as, inclusion: { in: TAGS }
      validates :truncate_tooltip, inclusion: { in: [ true, false, *TOOLTIP_SIDES.keys ] }

      part "astryx-component-text", "The text element. Clamped with its tooltip on, it is the tooltip's trigger: " \
                                    "its slot is tooltip-trigger, its id the tooltip's, and it sits in the tooltip's " \
                                    "display: contents wrapper",
           states: {
             "data-type" => { condition: "always - the type", values: TYPES.map { _1.to_s.dasherize } },
             "data-size" => { condition: "set when size: is", values: SIZES.map(&:to_s) },
             "data-color" => { condition: "always - the colour role", values: COLORS.map(&:to_s) },
             "data-weight" => { condition: "set when weight: is", values: WEIGHTS.map(&:to_s) },
             "data-display" => { condition: "set when it does not clamp", values: DISPLAYS.map(&:to_s) },
             "data-max-lines" => "set when it clamps: the line count",
             "data-word-break" => { condition: "set when it clamps", values: WORD_BREAKS.map { _1.to_s.dasherize } },
             "data-text-wrap" => { condition: "set when text_wrap: is", values: TEXT_WRAPS.map(&:to_s) },
             "data-justify" => { condition: "set when not start", values: %w[center end] },
             "data-capsize" => "set when capsize: is true",
             "data-strikethrough" => "set when strikethrough: is true",
             "data-tabular-numbers" => "set when tabular_numbers: is true"
           }

      # Enforces the text.
      # @api private
      def before_render
        ensure_content!
      end

      # The text, wrapped in Poetry's tooltip when it clamps with one.
      # @api private
      def call
        return element_tag(as, content, **root_attributes) unless tooltip?

        render(Poetry::Ui::Tooltip::Component.new(side: TOOLTIP_SIDES.fetch(tooltip_placement), side_offset: 4,
                                                  delay_duration: 200, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(compose: true) do |wiring|
            element_tag(as, content, **Poetry::Core::HTML::Attributes.merged(root_attributes, stimulus_attributes_for(:clamp),
                                                                              trigger_wiring(wiring)))
          end
          full_text
        end
      end

      # The root's attributes: the type, colour and every look the options
      # set, as data attributes the stylesheet reads.
      def root_attributes
        attrs = { "data-type" => type.to_s.dasherize, "data-color" => resolved_color.to_s }
        attrs["data-size"] = size.to_s if size
        attrs["data-weight"] = weight.to_s if weight
        if max_lines.positive?
          attrs["data-max-lines"] = max_lines.to_s
          attrs["data-word-break"] = (word_break || :break_word).to_s.dasherize
        else
          attrs["data-display"] = capsize ? "block" : display.to_s
        end
        attrs["data-text-wrap"] = text_wrap.to_s if text_wrap
        attrs["data-justify"] = justify.to_s unless justify == :start
        attrs["data-capsize"] = "" if capsize
        attrs["data-strikethrough"] = "" if strikethrough
        attrs["data-tabular-numbers"] = "" if tabular_numbers
        super(attrs)
      end

      private

      # The original's default colour for its type.
      def resolved_color
        color || { supporting: :secondary, inherit: :inherit }.fetch(type, :primary)
      end

      def tooltip? = max_lines.positive? && truncate_tooltip != false

      def tooltip_placement = truncate_tooltip == true ? :above : truncate_tooltip

      # The tooltip's trigger wiring, flat, without the opening actions the
      # controller gates: it opens the tooltip only while the box cuts the
      # text, and answers focus inside the text (focusin), not on it.
      def trigger_wiring(wiring)
        data = wiring.fetch(:data, {}).transform_keys { "data-#{_1}" }
        data["data-action"] = data["data-action"].to_s.split.grep_v(GATED).join(" ")
        { "id" => wiring[:id] }.merge(data)
      end

      # The text as the tooltip shows it: the element's words, without markup.
      def full_text = CGI.unescapeHTML(helpers.strip_tags(content.to_s)).squish
    end
  end
end
