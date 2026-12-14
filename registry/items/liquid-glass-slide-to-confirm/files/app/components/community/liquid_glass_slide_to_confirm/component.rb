# frozen_string_literal: true

module Community
  module LiquidGlassSlideToConfirm
    # A slide-to-confirm track whose thumb is a liquid glass lens: drag the
    # thumb to the end to run one deliberate action, let go early and it
    # springs back. Dragged, the thumb turns to clear glass that bends the
    # fill and the label it passes, stretches with its speed and pulls the
    # fill after it on a bridge that thins as they part, while the track
    # swells round it. At the end the track draws in to a ring round the
    # thumb (a spinner while the action runs), then the glass takes the
    # fill's colour and the chevron bends into a check beside the success
    # label. reset_after: opens it again.
    #
    # The server renders the finished, readable control: a role="slider"
    # named by its instruction, a white disc at the start and the
    # instruction beside it. A Stimulus controller runs the slide; in a
    # browser with WebGL2 it draws the thumb with liquid-glass-liquid-glass's
    # engine, and without it the thumb stays a plain white disc that still
    # drags, confirms and shows its success. The keyboard moves the thumb in
    # tenths with the arrows, End confirms, Home returns it and holding Space
    # or Enter glides it to the end.
    #
    # Reaching the end dispatches community--liquid-glass-slide-to-confirm:confirm.
    # A listener that passes a promise to event.detail.waitUntil keeps the
    # slide pending until it settles: fulfilled it succeeds, rejected it
    # springs back with error_label: and dispatches :error.
    #
    # With pull_page: the page leans in as the thumb is pulled and goes back
    # with it when it is let go early (the core's pullPage), so that the
    # sweepPage a :confirm listener plays takes the page from where the
    # slide left it. The slide sits in a box marked
    # data-liquid-glass-sweep-keep, which the page leans in around.
    #
    # Adapted from Liquid Glass's GlassSlideToConfirm (MIT, Copyright (c)
    # 2026 Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    # The glass is drawn by the engine of liquid-glass-liquid-glass.
    #
    # @example Send money, with a pending and a success label
    #   <%= liquid_glass_slide_to_confirm(pending_label: "Sending", success_label: "Sent",
    #                                     error_label: "Not sent, slide to retry") { "Slide to send $240" } %>
    # @example A bare track with its own icon, that opens again after 2.6 s
    #   <%= liquid_glass_slide_to_confirm(size: :xl, fill: false, mirror: true, success_label: "Stopped",
    #                                     reset_after: 2600) do |slide| %>
    #     <% slide.with_icon { tag.span(class: "size-7 rounded-md bg-current") } %>
    #     Slide to stop
    #   <% end %>
    # @example A fill in colours of its own, in a narrow width
    #   <%= liquid_glass_slide_to_confirm(size: :lg, fill_class: "bg-success text-white", class: "max-w-64") { "Unlock" } %>
    # @example After a slide: the page leans in with the pull (a :confirm listener then calls sweepPage)
    #   <div data-liquid-glass-sweep-keep class="rounded-[80px] px-8 pt-3 pb-16">
    #     <%= liquid_glass_slide_to_confirm(id: "open", pull_page: true) { "Slide to open" } %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :liquid_glass_slide_to_confirm

      SIZES = %i[sm md lg xl].freeze
      # Where the sweep after the slide comes from, for pull_page:.
      SIDES = %w[top bottom left right center].freeze
      # The default mark: one stroke of three points, a chevron that bends into the check.
      CHEVRON = "M9.5 5.5L16 12L9.5 18.5"
      CHECK = "M4.5 12.75L10.5 18.75L19.5 5.25"
      SPINNER = "M21 12a9 9 0 1 1-6.22-8.56"

      AGENT_RULES = [
        "The instruction is the content block, plain text: liquid_glass_slide_to_confirm { \"Slide to send $240\" }.",
        "Listen for community--liquid-glass-slide-to-confirm:confirm; pass a promise to event.detail.waitUntil " \
        "to stay pending until it settles (a rejection springs it back with error_label:).",
        "It fills its container: set its width on a parent or with class: (max-w-64).",
        "fill_class: takes the fill's bg-* and the text-* written on it; fill: false leaves the track bare.",
        "pull_page: true leans the page in with the pull, for a :confirm listener that calls sweepPage with " \
        "sweepFrom(event.target); wrap the slide in a box marked data-liquid-glass-sweep-keep."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--liquid-glass-slide-to-confirm" do
            register
            value :threshold, from: :threshold_share
            value :reset_after, from: :reset_after_ms
            value :hint, from: :hint_flag
            value :shimmer, from: :shimmer_flag
            value :fill, from: :fill_flag
            value :mirror, true, if: :mirror
            value :disabled, true, if: :disabled
            value :pending_label, if: :pending_label
            value :success_label, if: :success_label
            value :error_label, if: :error_label
            value :pull_page, true, if: :pull_page?
            value :pull_from, from: :pull_side, if: :pull_side
          end
        end
      end

      style :size, default: :md, required: true, variants: SIZES,
                   doc: ":sm, :md, :lg or :xl: a track 40, 48, 56 or 96 px tall, with the type and icon to match."

      renders_one :icon, doc: "The thumb's icon at rest, in place of the chevron; the check takes its place on a success."

      option :pending_label, :string, doc: "Written beside the spinner while a promise given to waitUntil runs."
      option :success_label, :string, doc: "Written beside the check once it succeeds."
      option :error_label, :string, doc: "Replaces the instruction after a failure, until the next slide."
      option :threshold, :float, default: 0.9,
                                 doc: "Share of the track the thumb must pass before letting go confirms; the end " \
                                      "itself confirms without letting go."
      option :reset_after, :integer, default: 0,
                                     doc: "Milliseconds after a success before the track opens again; 0 stays confirmed."
      option :hint, :boolean, default: true, doc: "Nudges the thumb every few seconds until it has been touched."
      option :shimmer, :boolean, default: true,
                                 doc: "The label is dim and a band of light crosses it, at rest and under the glass."
      option :fill_class, :string,
             doc: "The fill's bg-* and the text-* written on it (the theme's primary when unset); with fill: false " \
                  "it colours the success alone."
      option :fill, :boolean, default: true, doc: "false leaves the track bare: the thumb pulls no fill behind it."
      option :mirror, :boolean, default: false,
                                doc: "The held thumb's rim mirrors the page round the track, and the icon glows."
      option :disabled, :boolean, default: false, doc: "Dims the control and ignores the pointer and the keyboard."
      option :pull_page, ActiveModel::Type::Value.new, default: false,
             doc: "true, or the side the sweep after it comes from (:top, :bottom, :left, :right or :center; true is " \
                  "the sweep's own default): the page leans in as the thumb is pulled, for a sweepPage the :confirm " \
                  "listener plays. Only where a sweep can play."

      validates :threshold, numericality: { greater_than: 0, less_than_or_equal_to: 1 }
      validates :reset_after, numericality: { greater_than_or_equal_to: 0 }
      validate :pull_page_is_valid

      part "liquid-glass-slide-to-confirm", "The slider: the track the thumb runs in, named by the instruction",
           states: {
             "data-liquid-glass-host" => { condition: "always - marks it as glass for other glass on the page" },
             "data-state" => { condition: "always - where the action is", values: %w[idle pending success] },
             "data-disabled" => { condition: "disabled: true" },
             "data-liquid-glass-moving" => { condition: "while the glass draws the thumb" },
             "data-liquid-glass-traveling" => { condition: "while the thumb's glass is clear" }
           }
      part "liquid-glass-slide-to-confirm-canvas", "The canvas the thumb's glass is drawn in, placed by the engine"
      part "liquid-glass-slide-to-confirm-track", "The track; once confirmed its left edge retreats into the thumb"
      part "liquid-glass-slide-to-confirm-bed", "The track's grey pill, which swells round the held thumb"
      part "liquid-glass-slide-to-confirm-done", "The success colour under the thumb, without the glass"
      part "liquid-glass-slide-to-confirm-status", "The pending or success label, beside the drawn-in thumb"
      part "liquid-glass-slide-to-confirm-label", "The instruction (or the error label), beside the thumb",
           states: { "data-failed" => { condition: "after a failure, until the next slide" },
                     "data-shimmer" => { condition: "shimmer: true and not disabled" } }
      part "liquid-glass-slide-to-confirm-words", "The label's words and the band over them"
      part "liquid-glass-slide-to-confirm-dim", "The words, dim while the band of light runs"
      part "liquid-glass-slide-to-confirm-band", "The band of light that crosses the label"
      part "liquid-glass-slide-to-confirm-lit", "The label lit, seen through the band"
      part "liquid-glass-slide-to-confirm-fill", "The fill the thumb pulls behind it"
      part "liquid-glass-slide-to-confirm-copy", "The label's copy written on the fill"
      part "liquid-glass-slide-to-confirm-thumb", "The thumb"
      part "liquid-glass-slide-to-confirm-disc", "The white disc: the thumb's look until its glass draws; " \
                                                 "data-liquid-glass-slide=\"disc\" is where a sweep's ring opens"
      part "liquid-glass-slide-to-confirm-mark", "The thumb's icon at rest"
      part "liquid-glass-slide-to-confirm-glyph", "The icon: the chevron, or the icon slot"
      part "liquid-glass-slide-to-confirm-ink", "The chevron's stroke, which bends into the check"
      part "liquid-glass-slide-to-confirm-spinner", "The spinner, while the action runs"
      part "liquid-glass-slide-to-confirm-check", "The check, on a success"
      part "liquid-glass-slide-to-confirm-announcer", "Announces the pending, success and error labels"

      # The instruction is the content.
      # @api private
      def before_render
        return if text.present?

        raise ArgumentError, "liquid_glass_slide_to_confirm needs its instruction as the block: " \
                             "liquid_glass_slide_to_confirm { \"Slide to send $240\" }"
      end

      # The slider, named by its instruction, and a glass host.
      def root_attributes
        super({
          "role" => "slider", "tabindex" => disabled ? "-1" : "0", "aria-label" => text,
          "aria-valuemin" => "0", "aria-valuemax" => "100", "aria-valuenow" => "0",
          "aria-disabled" => ("true" if disabled), "data-liquid-glass-host" => "", "data-state" => "idle",
          "data-disabled" => ("" if disabled)
        }.compact)
      end

      # The instruction as plain text.
      def text = @text ||= helpers.strip_tags(content.to_s).squish

      private

      def size_name = size.to_sym

      def threshold_share = threshold.to_f

      def reset_after_ms = reset_after.to_i

      def hint_flag = hint == true

      def shimmer_flag = shimmer == true

      def fill_flag = fill == true

      # The page leans in with the pull: true, or the side its sweep comes from.
      def pull_page? = pull_page.present? && pull_page != false

      # The side given to pull_page:, nil for true (the sweep's own default).
      def pull_side = (pull_page.to_s if pull_page? && pull_page != true)

      def pull_page_is_valid
        return if !pull_page? || pull_page == true || SIDES.include?(pull_side)

        errors.add(:pull_page, "must be true or one of #{SIDES.join(', ')}")
      end

      # Only the instruction shimmers: not the label of a disabled slide.
      def shimmers? = shimmer == true && !disabled

      def fill_classes = fill_class.presence || css(:fill_default)

      # A part with its classes, those of its size and any more.
      def part_attributes(name, *more, **attrs)
        classes = [ css(name), *more ].compact_blank.join(" ")
        element_attributes(name, { "class" => classes, **attrs.transform_keys(&:to_s) })
      end

      def sized(name) = css(:"#{name}_#{size_name}")

      def thumb_classes = fill == true ? css(:thumb_on_fill) : css(:thumb_bare)

      # The label: hidden from a screen reader (the slider is named by it), dim while its band runs.
      def label_attributes
        part_attributes(:label, sized(:label), "aria-hidden" => "true", "data-shimmer" => ("" if shimmers?))
      end

      # An SVG of the original's 24-unit grid, stroked in the current colour.
      def stroke_svg(path_d, width:, spin: false, ink: false)
        path = ink ? element_tag(:path, "", "d" => path_d, "data-slot" => "liquid-glass-slide-to-confirm-ink") : element_tag(:path, "", "d" => path_d)
        element_tag(:svg, path, "viewBox" => "0 0 24 24", "fill" => "none", "stroke" => "currentColor",
                                "stroke-width" => width.to_s, "stroke-linecap" => "round", "stroke-linejoin" => "round",
                                "aria-hidden" => "true", "data-liquid-glass-spin" => ("" if spin))
      end

      # The icon at rest: the slot, or the chevron that bends into the check.
      def glyph_content = icon? ? icon : stroke_svg(CHEVRON, width: 2.25, ink: true)

      def spinner_svg = stroke_svg(SPINNER, width: 2.5, spin: true)

      # The check is thicker beside an icon of the page's own, as the original draws it.
      def check_svg = stroke_svg(CHECK, width: icon? ? 2.5 : 2.25)
    end
  end
end
