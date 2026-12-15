# frozen_string_literal: true

module Community
  module AstryxComponentStepper
    # A stepper: progress through a sequence of steps, drawn as an ordered
    # list (not a navigation landmark) named "Progress". Each step is a 4px
    # bar segment above (or beside) its indicator and label, filled in the
    # theme's primary for the steps done and the current one; the current
    # step carries aria-current="step", the steps done say "completed" to a
    # screen reader. The indicator is a numbered badge until the step is
    # reached, then a check, the current step a ring (indicator: :auto), or
    # always the number, nothing, or a glyph of the host's. on_track puts the
    # indicators on the line as beads.
    #
    # Steps are declared in the block with stepper.step(label:, ...), each
    # with its own description, status, indicator, disabled and optional
    # marks, end content, an address and a content slot. clickable: true
    # makes every step a button: a press dispatches the cancelable
    # community--astryx-component-stepper:step-click with { index } and,
    # unless a listener cancels it, moves the current step in the browser,
    # the fill growing along the track on a move of one step forward. A
    # step with href: is a link instead.
    #
    # A horizontal stepper narrower than minimum_step_width a step (112px)
    # drops its labels for a bare segmented track with a centred summary of
    # the current step below it, between Previous and Next when steps can
    # be chosen. The switch is a container query written from the step
    # count, so the server's page is already in its narrow form.
    #
    # A script changes a step after load by writing on its <li>
    # data-astryx-component-stepper-status (accent, success, warning,
    # error; removed for none), -indicator (auto, number, none, custom or a
    # glyph declared with stepper.glyph(name)) and -disabled, as the
    # original re-renders a Step with new props. The controller re-paints
    # that step (its glyph, the words a screen reader hears, its button's
    # name, its summary entry) from the glyphs and words the server
    # rendered once in the stepper's <template>, and dispatches nothing. A
    # button's command "--status" or "--indicator" (its value "2 error")
    # writes the same attributes.
    #
    # Adapted from Astryx's Stepper and Step (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Stepper/Stepper.tsx, Step.tsx, StepperContext.ts and
    # StepStatus.ts at v0.7.22, with the English from
    # packages/core/locales/en.json.
    #
    # @example A checkout, its steps chosen in the browser
    #   <%= astryx_component_stepper(active_step: 2, clickable: true) do |stepper| %>
    #     <% stepper.step(label: "Cart") %>
    #     <% stepper.step(label: "Shipping") %>
    #     <% stepper.step(label: "Payment") %>
    #   <% end %>
    # @example A vertical flow whose steps hold content
    #   <%= astryx_component_stepper(active_step: 0, orientation: :vertical) do |stepper| %>
    #     <% stepper.step(label: "Billing address", description: "Used for invoices") do %>
    #       <%= poetry_button { "Save address" } %>
    #     <% end %>
    #     <% stepper.step(label: "Payment", status: :error, description: "Card declined") %>
    #   <% end %>
    # @example A step a script marks busy, then in error
    #   <%= astryx_component_stepper(active_step: 1, id: "checkout-steps") do |stepper| %>
    #     <% stepper.glyph(:busy, icon: :"loader-circle") %>
    #     <% %w[Cart Shipping Payment].each { stepper.step(label: it) } %>
    #   <% end %>
    #   <%= poetry_button(command: "--status", commandfor: "checkout-steps", value: "1 error") { "Reject shipping" } %>
    #   <%# A script: step.setAttribute("data-astryx-component-stepper-indicator", "busy") %>
    class Component < Poetry::Core::Component
      helper :astryx_component_stepper

      IDENTIFIER = :"community--astryx-component-stepper"
      ORIENTATIONS = %i[horizontal vertical].freeze
      DENSITIES = %i[compact balanced spacious].freeze
      INDICATOR_POSITIONS = %i[separated on_track].freeze
      COLLAPSED_VARIANTS = %i[with_label_and_controls with_label hidden_label].freeze
      STATUSES = %i[accent success warning error].freeze
      INDICATORS = %i[auto number none].freeze
      # The status glyphs of the original's icon registry, as Lucide names.
      STATUS_GLYPHS = { success: :"circle-check", warning: :"triangle-alert", error: :"circle-x" }.freeze
      # A glyph's name, which a script writes as a step's indicator; never
      # one of the presets.
      GLYPH_NAME = /\A[a-z][a-z0-9_-]*\z/
      RESERVED_GLYPHS = %w[auto number none custom].freeze
      # The attributes a script writes on a step's <li> to change it.
      SEAM = { status: "data-astryx-component-stepper-status", indicator: "data-astryx-component-stepper-indicator",
               disabled: "data-astryx-component-stepper-disabled" }.freeze
      # The width a step needs to keep its label, as the original's default.
      MINIMUM_STEP_WIDTH = 112
      # The original's English for each string, the default of its lookup.
      ENGLISH = {
        label: "Progress", previous_step: "Previous step", next_step: "Next step",
        go_to_step: "Go to step %{step_number}: %{label}",
        go_to_step_with_status: "Go to step %{step_number}: %{label}, %{status}",
        optional: "Optional", completed: "completed", warning: "warning", error: "error", unavailable: "unavailable"
      }.freeze

      AGENT_RULES = [
        "Declare the steps in the block with stepper.step(label:, ...); nothing else goes in it.",
        "active_step: is the zero-based index of the current step; the steps before it read as done.",
        "clickable: true makes each step a button that dispatches community--astryx-component-stepper:step-click " \
        "with { index } and moves there unless a listener cancels it; href: on a step makes it a link.",
        "status: colours a step's indicator (accent, success, warning, error); it never colours the track.",
        "Keep labels short; a horizontal stepper narrower than minimum_step_width: a step shows a summary row instead.",
        "To change a step after load, write data-astryx-component-stepper-status, -indicator or -disabled on its <li>; " \
        "never copy or rewrite the stepper's inner markup. Declare a glyph a script will switch to with stepper.glyph(name)."
      ].freeze

      requires_content "the steps: stepper.step(label:) for each"

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :active_step
            action :press, on: :click
            action :command, on: :command
          end
        end
      end

      option :active_step, :integer, required: true, doc: "The zero-based index of the current step."
      option :orientation, :symbol, default: :horizontal, doc: "horizontal (the default) or vertical."
      option :label, :string, doc: "The list's accessible name (\"Progress\")."
      option :density, :symbol, default: :balanced,
                                doc: "compact, balanced or spacious: a step's padding, 4, 8 or 12px (and 12px inline)."
      option :indicator_position, :symbol, default: :separated,
                                           doc: "separated puts the indicator beside the label; on_track puts it on the line."
      option :minimum_step_width, :float, default: MINIMUM_STEP_WIDTH,
                                          doc: "The pixels a horizontal step needs before the stepper takes its narrow form."
      option :collapsed_variant, :symbol, default: :with_label_and_controls,
                                          doc: "The narrow form's row: with_label_and_controls, with_label or hidden_label."
      option :clickable, :boolean, default: false,
                                   doc: "Every step a button that dispatches step-click and moves there in the browser."

      validates :orientation, inclusion: { in: ORIENTATIONS }
      validates :density, inclusion: { in: DENSITIES }
      validates :indicator_position, inclusion: { in: INDICATOR_POSITIONS }
      validates :collapsed_variant, inclusion: { in: COLLAPSED_VARIANTS }

      part "astryx-component-stepper",
           "The stepper's frame: the list, and below a horizontal one the summary row of its narrow form",
           states: {
             "data-orientation" => { condition: "always", values: ORIENTATIONS.map(&:to_s) },
             "data-indicator-position" => { condition: "always", values: %w[separated on-track] },
             "data-astryx-component-stepper-collapse" => "a horizontal stepper's narrow width in pixels, which its <style> block names"
           }
      part "astryx-component-stepper-list", "The <ol>, named by label:"
      part "astryx-component-stepper-step", "One step's <li>; aria-current=\"step\" on the current one",
           states: {
             "data-progress" => { condition: "always", values: %w[completed in-progress not-started] },
             "data-layout" => { condition: "always", values: %w[separated-x separated-y track-x track-y] },
             "data-status" => "set with status:",
             "data-disabled" => "set when the step is disabled",
             "data-fill" => "leaving or arriving while a one-step advance grows the fill",
             SEAM[:status] => "the status a script asks for (accent, success, warning, error); absent for none",
             SEAM[:indicator] => "the indicator a script asks for (number, none, custom or a declared glyph); absent for auto",
             SEAM[:disabled] => "present while a script (or disabled:) asks for the step disabled"
           }
      part "astryx-component-stepper-bar", "A separated step's 4px bar segment"
      part "astryx-component-stepper-connector", "An on-track step's line segment before, after or beside its content"
      part "astryx-component-stepper-body", "A vertical separated step's column beside its bar"
      part "astryx-component-stepper-target", "A step's indicator and label: a button, a link or a plain box"
      part "astryx-component-stepper-row", "The indicator and the label row"
      part "astryx-component-stepper-line", "An on-track step's label row"
      part "astryx-component-stepper-labels", "An on-track step's label and description"
      part "astryx-component-stepper-track", "A horizontal on-track step's line with its indicator"
      part "astryx-component-stepper-rail", "A vertical on-track step's line with its indicator"
      part "astryx-component-stepper-indicator", "The number, check, ring, status glyph or the host's glyph"
      part "astryx-component-stepper-label", "The step's label, cut with an ellipsis when narrow"
      part "astryx-component-stepper-status-text", "The status word a screen reader hears beside the label"
      part "astryx-component-stepper-optional", "\"• Optional\" after the label"
      part "astryx-component-stepper-description-row", "A separated step's description, lined up with its label"
      part "astryx-component-stepper-description", "The description under the label"
      part "astryx-component-stepper-content", "The step's content slot"
      part "astryx-component-stepper-content-wrap", "A vertical on-track step's content beside its line"
      part "astryx-component-stepper-compact-track", "A horizontal on-track step's line in the narrow form"
      part "astryx-component-stepper-name", "The words a narrow step keeps for a screen reader"
      part "astryx-component-stepper-summary", "The narrow form's row under the track"
      part "astryx-component-stepper-summary-body", "The summary's centred column, hidden from assistive technology"
      part "astryx-component-stepper-summary-entry", "One step's summary; only the current one shows"
      part "astryx-component-stepper-parts",
           "The <template> of glyphs and words the controller re-paints a step from: the check, number, ring and " \
           "status glyphs, the status words, the button names' formats and the glyphs declared with stepper.glyph"

      # Runs the block that declares the steps, and raises without one.
      # @api private
      def before_render
        ensure_content!
        content
        raise ArgumentError, "astryx_component_stepper needs at least one stepper.step" if steps.empty?
      end

      # The frame: the narrow form's <style> block, the list, the summary.
      # @api private
      def call
        element_tag(:div, safe_join([ collapse_style, list, summary, parts ].compact), **root_attributes)
      end

      # The root's layout, and the narrow width its <style> block names.
      def root_attributes
        own = { "data-orientation" => orientation.to_s, "data-indicator-position" => indicator_position.to_s.dasherize }
        own["data-astryx-component-stepper-collapse"] = threshold if horizontal?
        super(own)
      end

      # Declares one step. label: names it; description: sits under the
      # label; status: (accent, success, warning, error) colours its
      # indicator; indicator: is :auto, :number, :none or the host's markup,
      # and icon: a Lucide name drawn as the indicator; disabled: true dims
      # it and refuses a press; optional: true adds "• Optional";
      # end_content: is markup at the end of the label row; href: makes it a
      # link; density: overrides the stepper's; index: is its place in the
      # flow (its position by default). The block is its content slot.
      # @return [nil]
      def step(label:, description: nil, status: nil, indicator: :auto, icon: nil, disabled: false, optional: false,
               href: nil, end_content: nil, density: nil, index: nil, &block)
        raise ArgumentError, "astryx_component_stepper step needs a label:" if label.blank?

        steps << Step.new(
          position: steps.size, index: index.nil? ? steps.size : Integer(index), label: label.to_s,
          description: description.presence&.to_s, status: pick(:status, status, STATUSES),
          indicator: indicator_of(indicator, icon), glyph: glyph_of(indicator, icon),
          disabled: disabled ? true : false, optional: optional ? true : false, href: href.presence&.to_s,
          end_content:, density: pick(:density, density, DENSITIES), content: block ? helpers.capture(&block).presence : nil
        )
        nil
      end

      # Declares a glyph a script may make a step's indicator by writing its
      # name as the step's data-astryx-component-stepper-indicator: a Lucide
      # icon by icon:, or the markup the block returns (a small spinner for
      # a step being checked). It is rendered once, in the stepper's
      # <template>.
      # @return [nil]
      def glyph(name, icon: nil, &block)
        key = name.to_s
        unless key.match?(GLYPH_NAME) && !RESERVED_GLYPHS.include?(key)
          raise ArgumentError, "astryx_component_stepper glyph name must be a lowercase word other than #{RESERVED_GLYPHS.join(", ")}, " \
                               "not #{name.inspect}"
        end

        markup = icon.present? ? render(Poetry::Ui::Icon::Component.new(name: icon)) : (helpers.capture(&block) if block)
        raise ArgumentError, "astryx_component_stepper glyph #{key} needs icon: or a block" if markup.blank?

        glyphs[key] = markup
        nil
      end

      # One declared step.
      Step = Data.define(:position, :index, :label, :description, :status, :indicator, :glyph, :disabled, :optional,
                         :href, :end_content, :density, :content)

      private

      def steps = @steps ||= []

      def glyphs = @glyphs ||= {}

      def horizontal? = orientation == :horizontal
      def on_track? = indicator_position == :on_track

      def layout = "#{on_track? ? "track" : "separated"}-#{horizontal? ? "x" : "y"}"

      # A step's place against the current one.
      def progress_of(step)
        return "in-progress" if step.index == active_step

        step.index < active_step ? "completed" : "not-started"
      end

      def interactive?(step) = clickable || step.href.present?

      # The narrow form's width, in pixels: a step's minimum times the steps.
      def threshold
        width = minimum_step_width.to_f
        width = MINIMUM_STEP_WIDTH unless width.finite? && width.positive?
        total = (width * steps.size).round(2)
        total == total.to_i ? total.to_i.to_s : total.to_s
      end

      # The narrow form, as a container query on the frame. The width is a
      # number this class wrote, so nothing a caller passes reaches the rule.
      def collapse_style
        return unless horizontal?

        root = "[data-astryx-component-stepper-collapse=\"#{threshold}\"]"
        item = "#{root} > [data-slot=\"astryx-component-stepper-list\"] > [data-slot=\"astryx-component-stepper-step\"]"
        sheet = "@container astryx-component-stepper (width < #{threshold}px) { " \
                "#{item} > :is([data-slot=\"astryx-component-stepper-target\"], [data-slot=\"astryx-component-stepper-content\"]) " \
                "{ display: none; } " \
                "#{item} > [data-slot=\"astryx-component-stepper-compact-track\"] { display: flex; } " \
                "#{item} > [data-slot=\"astryx-component-stepper-name\"] { display: block; } " \
                "#{root} > [data-slot=\"astryx-component-stepper-summary\"] { display: flex; } }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- built from a number this class wrote
      end

      def list
        items = steps.map { step_item(it) }
        element_tag(:ol, safe_join(items), **element_attributes(:list, { "aria-label" => label.presence || say(:label) }))
      end

      def step_item(step)
        progress = progress_of(step)
        attrs = { "data-index" => step.index, "data-progress" => progress, "data-layout" => layout,
                  "data-density" => (step.density || density).to_s, "data-indicator" => step.indicator }
        attrs["data-status"] = step.status.to_s if step.status
        attrs["data-disabled"] = "" if step.disabled
        attrs["aria-current"] = "step" if progress == "in-progress"
        attrs.merge!(seam_attributes(step))
        element_tag(:li, safe_join(step_parts(step, progress).compact), **element_attributes(:step, attrs))
      end

      # What the server drew, in the attributes a script writes to change
      # it: each is absent at its default.
      def seam_attributes(step)
        attrs = {}
        attrs[SEAM[:status]] = step.status.to_s if step.status
        attrs[SEAM[:indicator]] = step.indicator unless step.indicator == "auto"
        attrs[SEAM[:disabled]] = "" if step.disabled
        attrs
      end

      def step_parts(step, progress)
        case layout
        when "separated-y"
          [ bar(step, progress), element_tag(:div, safe_join([ separated_target(step, progress), content_slot(step) ].compact),
                                             **element_attributes(:body)) ]
        when "separated-x"
          [ bar(step, progress), separated_target(step, progress), content_slot(step), compact_name(step, progress) ]
        when "track-x"
          [ track_x_target(step, progress), compact_track(step, progress), compact_name(step, progress), content_slot(step) ]
        else
          [ track_y_target(step, progress), track_y_content(step, progress) ]
        end
      end

      def axis = horizontal? ? "x" : "y"

      def bar(step, progress)
        element_tag(:div, "", **element_attributes(:bar, { "aria-hidden" => "true", "data-progress" => progress, "data-axis" => axis }))
      end

      def connector(role, progress)
        attrs = { "aria-hidden" => "true", "data-role" => role, "data-progress" => progress, "data-axis" => role == "content" ? "y" : axis }
        element_tag(:span, "", **element_attributes(:connector, attrs))
      end

      # A step's press target, a link or a plain box round what it shows.
      def target(step, progress, inner)
        return element_tag(:div, inner, **element_attributes(:target)) unless interactive?(step)

        attrs = { "aria-label" => step_name(step, progress), "data-name" => step_name(step, "not-started"),
                  "data-completed-name" => step_name(step, "completed") }
        attrs["aria-describedby"] = description_id(step) if step.description
        if step.href && !step.disabled
          element_tag(:a, inner, **element_attributes(:target, attrs.merge("href" => step.href)))
        else
          attrs["aria-disabled"] = "true" if step.disabled
          element_tag(:button, inner, **element_attributes(:target, attrs.merge("type" => "button")))
        end
      end

      def separated_target(step, progress)
        parts = [ row(step, progress) ]
        if step.description
          description = element_tag(:span, step.description, **element_attributes(:description))
          parts << element_tag(:span, description, **element_attributes(:description_row, { "id" => description_id(step) }))
        end
        target(step, progress, safe_join(parts))
      end

      def track_x_target(step, progress)
        labels = element_tag(:span, safe_join([ line(step, progress), track_description(step) ].compact), **element_attributes(:labels))
        target(step, progress, safe_join([ track(step, progress), " ", labels ]))
      end

      def track(step, progress)
        parts = [ connector("lead", progress), indicator(step, progress), connector("rail", progress) ]
        element_tag(:span, safe_join(parts.compact), **element_attributes(:track))
      end

      # The track again, outside any button, for the narrow form.
      def compact_track(step, progress)
        element_tag(:div, track(step, progress), **element_attributes(:compact_track, { "aria-hidden" => "true" }))
      end

      def track_y_target(step, progress)
        rail = element_tag(:span, safe_join([ connector("lead", progress), indicator(step, progress), connector("rail", progress) ].compact),
                           **element_attributes(:rail))
        labels = element_tag(:span, safe_join([ line(step, progress), track_description(step) ].compact), **element_attributes(:labels))
        target(step, progress, safe_join([ rail, " ", labels ]))
      end

      # A vertical on-track step's content beside a line segment that
      # carries the track down to the next step.
      def track_y_content(step, progress)
        return unless step.content

        element_tag(:div, safe_join([ connector("content", progress), element_tag(:div, step.content, **element_attributes(:content)) ]),
                    **element_attributes(:content_wrap))
      end

      def track_description(step)
        return unless step.description

        element_tag(:span, step.description, **element_attributes(:description, { "id" => description_id(step) }))
      end

      def content_slot(step)
        element_tag(:div, step.content, **element_attributes(:content)) if step.content
      end

      # The indicator and the label row of a separated step and the summary.
      def row(step, progress, indicator: true)
        parts = [ (indicator(step, progress) if indicator), " ", *label_parts(step, progress) ]
        element_tag(:span, safe_join(parts.compact), **element_attributes(:row))
      end

      # An on-track step's label row: centred under its bead, or beside it.
      def line(step, progress)
        element_tag(:span, safe_join(label_parts(step, progress).compact),
                    **element_attributes(:line, { "data-align" => horizontal? ? "center" : "start" }))
      end

      def label_parts(step, progress)
        state = state_attributes(step, progress)
        parts = [ element_tag(:span, step.label, **element_attributes(:label, state)), status_text(step, progress) ]
        if step.optional
          parts << element_tag(:span, "•", **element_attributes(:optional, { "data-mark" => "dot" }))
          parts << element_tag(:span, say(:optional), **element_attributes(:optional))
        end
        parts << step.end_content
      end

      def state_attributes(step, progress)
        attrs = { "data-progress" => progress }
        attrs["data-status"] = step.status.to_s if step.status
        attrs["data-disabled"] = "" if step.disabled
        attrs
      end

      # The word a screen reader hears for the step's status: error and
      # warning always, completed for a success and for a step done. A
      # step's own "completed" carries its progress, so it shows only once
      # the step is done.
      def status_text(step, progress)
        if %i[error warning success].include?(step.status)
          element_tag(:span, status_word(step, progress), **element_attributes(:status_text))
        else
          element_tag(:span, say(:completed), **element_attributes(:status_text, { "data-progress" => progress }))
        end
      end

      def status_word(step, progress)
        case step.status
        when :error then say(:error)
        when :warning then say(:warning)
        else say(:completed) if step.status == :success || progress == "completed"
        end
      end

      # A button's name: "Go to step 3: Payment", with its status word.
      def step_name(step, progress)
        word = status_word(step, progress)
        values = { step_number: step.index + 1, label: step.label }
        word ? say(:go_to_step_with_status, **values, status: word) : say(:go_to_step, **values)
      end

      # What a narrow step keeps for a screen reader: its label, its status
      # word and, when disabled, "unavailable".
      def compact_name(step, progress)
        parts = [ element_tag(:span, step.label), status_text(step, progress) ]
        parts << unavailable_word if step.disabled
        element_tag(:span, safe_join(parts, " "), **element_attributes(:name))
      end

      def unavailable_word = element_tag(:span, say(:unavailable), "data-astryx-component-stepper-word" => "unavailable")

      # The indicator, holding every form the step can take so a move in
      # the browser only rewrites its progress: the number, the check and
      # the ring for :auto (a status glyph in place of the first two), the
      # number for :number, the host's glyph for a custom one. :none keeps
      # an empty, hidden box, which a script's later indicator fills.
      def indicator(step, progress)
        attrs = state_attributes(step, progress).merge("aria-hidden" => "true", "data-indicator" => step.indicator)
        return element_tag(:span, "", **element_attributes(:indicator, attrs.merge("hidden" => true))) if step.indicator == "none"

        forms = case step.indicator
        when "custom" then step.glyph
        when "number" then number_form(step)
        else safe_join(auto_forms(step))
        end
        element_tag(:span, forms, **element_attributes(:indicator, attrs))
      end

      def auto_forms(step)
        first = step.status && STATUS_GLYPHS.key?(step.status) ? [ status_form(step.status) ] : [ form("check", check_glyph), number_form(step) ]
        [ *first, form("current", current_glyph) ]
      end

      def status_form(status) = form("status", render(Poetry::Ui::Icon::Component.new(name: STATUS_GLYPHS.fetch(status))))

      def form(name, glyph) = element_tag(:span, glyph, "data-form" => name)

      def number_form(step) = element_tag(:span, (step.index + 1).to_s, "data-form" => "number")

      # The filled circle with a check of a step done.
      def check_glyph
        element_tag(:svg, safe_join([
                                      element_tag(:circle, "", cx: 8, cy: 8, r: 8, fill: "currentColor"),
                                      element_tag(:path, "", d: "M4.75 8.25 7 10.5l4.25-4.5", "stroke-width": "1.75",
                                                             "stroke-linecap": "round", "stroke-linejoin": "round")
                                    ]), width: 16, height: 16, viewBox: "0 0 16 16", fill: "none")
      end

      # The dot in a ring of the current step.
      def current_glyph
        element_tag(:svg, safe_join([
                                      element_tag(:circle, "", cx: 8, cy: 8, r: 7, stroke: "currentColor", "stroke-width": 2),
                                      element_tag(:circle, "", cx: 8, cy: 8, r: 4, fill: "currentColor")
                                    ]), width: 16, height: 16, viewBox: "0 0 16 16", fill: "none")
      end

      # What the controller re-paints a step from when a script changes it,
      # rendered once: every indicator form (the number left empty, the
      # controller writes the step's), the status words, the formats of a
      # button's name, the word a disabled narrow step adds, and the
      # declared glyphs. Each entry's children are what is copied.
      def parts
        entries = [
          part_entry("check", form("check", check_glyph)),
          part_entry("number", element_tag(:span, "", "data-form" => "number")),
          part_entry("current", form("current", current_glyph)),
          *STATUS_GLYPHS.keys.map { part_entry(it.to_s, status_form(it)) },
          *%i[completed warning error].map { part_entry("word-#{it}", say(it)) },
          part_entry("go-to-step", say(:go_to_step, step_number: "%{step_number}", label: "%{label}")),
          part_entry("go-to-step-with-status",
                     say(:go_to_step_with_status, step_number: "%{step_number}", label: "%{label}", status: "%{status}")),
          part_entry("unavailable", safe_join([ " ", unavailable_word ])),
          *glyphs.map { |name, markup| element_tag(:span, markup, "data-astryx-component-stepper-glyph" => name) }
        ]
        element_tag(:template, safe_join(entries), **element_attributes(:parts))
      end

      def part_entry(name, content) = element_tag(:span, content, "data-astryx-component-stepper-part" => name)

      # The narrow form's row: the current step's summary, between Previous
      # and Next when steps can be chosen.
      def summary
        return unless horizontal? && collapsed_variant != :hidden_label

        body = element_tag(:div, safe_join(steps.map { summary_entry(it) }),
                           **element_attributes(:summary_body, { "aria-hidden" => "true" }))
        parts = controls? ? [ control(:previous), body, control(:next) ] : [ body ]
        element_tag(:div, safe_join(parts), **element_attributes(:summary))
      end

      def controls? = collapsed_variant == :with_label_and_controls && steps.any? { interactive?(it) }

      # A step drawn as the current one, shown while it is.
      def summary_entry(step)
        parts = [ row(step, "in-progress", indicator: !on_track?) ]
        parts << element_tag(:span, step.description, **element_attributes(:description)) if step.description
        attrs = { "data-index" => step.index }
        attrs["hidden"] = true unless step.index == active_step
        element_tag(:div, safe_join(parts), **element_attributes(:summary_entry, attrs))
      end

      # Previous or Next: a ghost chevron button with its name in a
      # tooltip, aria-disabled when no enabled step lies that way.
      def control(kind)
        name = say(kind == :previous ? :previous_step : :next_step)
        attrs = { data: { astryx_component_stepper_control: kind } }
        attrs[:"aria-disabled"] = "true" if adjacent(kind == :previous ? -1 : 1).nil?
        tooltip = Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200, class: "contents",
                                                     content_class: "astryx-component-tooltip")
        render(tooltip) do |tip|
          tip.with_trigger(variant: :ghost, size: :icon, label: name, **attrs) do
            render(Poetry::Ui::Icon::Component.new(name: kind == :previous ? :"chevron-left" : :"chevron-right", class: css(:chevron)))
          end
          name
        end
      end

      # The nearest enabled step before (-1) or after (1) the current one.
      def adjacent(delta)
        candidates = steps.reject(&:disabled).map(&:index)
        delta.negative? ? candidates.select { it < active_step }.max : candidates.select { it > active_step }.min
      end

      def base_id = @base_id ||= html_attributes[:id].presence || poetry_instance_id("astryx-component-stepper")

      def description_id(step) = "#{base_id}-step-#{step.position}-description"

      # A step's indicator: a preset, or "custom" for a glyph of the host's.
      def indicator_of(indicator, icon)
        return "custom" if icon.present? || indicator.is_a?(ActiveSupport::SafeBuffer)

        pick(:indicator, indicator || :auto, INDICATORS).to_s
      end

      # The host's glyph for a custom indicator: a Lucide icon by name, or
      # the markup given as indicator:.
      def glyph_of(indicator, icon)
        return render(Poetry::Ui::Icon::Component.new(name: icon)) if icon.present?

        indicator if indicator.is_a?(ActiveSupport::SafeBuffer)
      end

      # A value from a fixed list, or nil; a value off the list raises.
      def pick(name, value, allowed)
        return if value.nil?

        chosen = value.to_s.to_sym
        return chosen if allowed.include?(chosen)

        raise ArgumentError, "astryx_component_stepper step #{name}: must be one of #{allowed.inspect}, not #{value.inspect}"
      end

      def say(key, **values)
        t("community.astryx_component_stepper.#{key}", default: ENGLISH.fetch(key), **values)
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no request or session to keep one in (a broadcast rendered in a
      # job).
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
