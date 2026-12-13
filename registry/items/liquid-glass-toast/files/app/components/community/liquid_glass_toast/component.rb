# frozen_string_literal: true

module Community
  module LiquidGlassToast
    # A stack of glass toasts: Poetry's toaster, placed once in the layout,
    # whose toasts are panes of frosted liquid glass. Every Poetry toast
    # that lands in it (rendered in it, stamped from a <template> by a
    # trigger, or appended by a Turbo Stream) wears the glass of a surface
    # that opens over the page. As a toast arrives the page leans in towards
    # the place it is about to stand and lets go with a ripple; the toast
    # comes up out of it on a spring. Newer toasts pile up in front, the
    # ones behind a little smaller and showing 10 px under it. A press on
    # the pile, or the keyboard's focus coming into it, opens it into a list
    # under a header with the list's name and two glass buttons: Show less
    # folds it back, and a cross that opens into Clear under the pointer
    # dismisses every toast. A toast is swiped away towards the edge it
    # stands on (or the end it is aligned to), closed from the button in its
    # corner or with Escape, or leaves by itself; however it goes, it fades
    # where it stands as what it says blurs away.
    #
    # Poetry's toaster and toast own the behaviour: the region and its
    # hotkey, the visible limit and its queue, each toast's timer (held here
    # while the pointer or focus is anywhere in the stack), the
    # announcements and Escape. The server renders every toast finished, a
    # frosted panel; the glass, drawn by the core's controller, takes over
    # once its first frame is drawn, and without WebGL2 the panel stays and
    # the page keeps still.
    #
    # Adapted from Liquid Glass's GlassToaster and GlassToast (MIT,
    # Copyright (c) 2026 Bilal Abdullah Gürşen),
    # https://github.com/bilalgursen/liquid-glass. The glass is
    # liquid-glass-liquid-glass's, its lean the core's glass_gather, and the
    # header's buttons are liquid-glass-button's.
    #
    # @example Once in the layout, with the flash as toasts
    #   <%= liquid_glass_toast(title: "Notifications") do %>
    #     <% flash.each do |_kind, message| %>
    #       <%= poetry_toast do |toast| %>
    #         <% toast.with_title { message } %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    # @example A glass button that shows a toast with no round trip
    #   <%= liquid_glass_button(icon: :bell, icon_position: :start,
    #                           data: Community::LiquidGlassToast::Component.trigger_data(template: "event-created")) { "Notify" } %>
    #   <template id="event-created">
    #     <%= poetry_toast(duration: 5000) do |toast| %>
    #       <% toast.with_title { "Event created" } %>
    #       <% toast.with_description { "Friday, June 12 at 10:00" } %>
    #       <% toast.with_action { "Undo" } %>
    #     <% end %>
    #   </template>
    # @example At the bottom of the screen, in the middle, always a list
    #   <%= liquid_glass_toast(side: :bottom, align: :center, expanded: true, title: "Messages") %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_toast

      GLASS = Community::LiquidGlassLiquidGlass::Component
      BUTTON = Community::LiquidGlassButton::Component
      TOASTER = Poetry::Ui::Toaster::Component
      IDENTIFIER = "community--liquid-glass-toast"
      SIDES = %i[top bottom].freeze
      ALIGNS = %i[start center end].freeze
      # Poetry's toaster's corner for each side and end of the screen.
      CORNERS = { start: "left", center: "center", end: "right" }.freeze
      TINT = 0.6
      BLUR = 10.25
      # The toast's own glass, that of every surface that opens over the
      # page: a card's saturation under a 60% tint (white, or black on a dark
      # page), a 10.25 px frost that lets 11% of the sharp page through and is
      # a little heavier at the rim, a bend that stays close to the edge and a
      # 0.3 px line, black at 8% on light glass and white at 79% on dark. No
      # light of its own: a toast is a surface.
      OPTICS = { bend_mode: "radial", border_color: "#000000", border_alpha: 0.08, border_width: 0.3, frost_mix: 0.89,
                 frost_edge: 1.15, saturation: 1.5, refraction: 1, bend_depth: 0.7, bend_curve: 12, dispersion: 0,
                 magnify: 0, light: 0, cursor_light: false, shadow: 0 }.freeze
      DARK = { tint_color: "#000000", border_color: "#ffffff", border_alpha: 0.79 }.freeze
      # A toast travels over a page that stays where it is: its glass takes
      # its picture of the page this much wider than itself, and keeps its width.
      SLACK = { x: 96, y: 240, fixed_width: true }.freeze
      LABELS = { less: "Show less", clear: "Clear" }.freeze
      # The header's frost: layers of the page's own backdrop blur, each more blurred.
      HAZE_LAYERS = 4

      AGENT_RULES = [
        "Render liquid_glass_toast once in the layout; toasts are Poetry's: poetry_toast in its block, in a " \
        "<template> a trigger stamps, or turbo_stream.poetry_toast.",
        "A toast with an action is kept by Poetry until it is closed: pass duration: 5000 for one that leaves by itself.",
        "A glass button shows a templated toast with data: Community::LiquidGlassToast::Component.trigger_data(template:).",
        "Keep toasts rare: the page leans in for each one (gather: false keeps it still)."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :glass, from: :glass_value
            value :gather
            value :expanded
            value :offset
            value :tint
            value :blur
            action :down, on: :pointerdown
            action :drag, on: :pointermove
            action :lift, on: %i[pointerup pointercancel]
            action :press, on: :click
            action :hold, on: %i[pointerenter focusin]
            action :release, on: %i[pointerleave focusout]
            action :arrived, on: :"poetry:toast:show"
          end
        end
        on :head do
          controller(IDENTIFIER.to_sym) { target :head }
        end
        on :haze do
          controller(IDENTIFIER.to_sym) { target :haze }
        end
        on :haze_layer do
          controller(IDENTIFIER.to_sym) { target :layer }
        end
        on :reveal do
          controller(IDENTIFIER.to_sym) { target :reveal }
        end
        on :less do
          controller IDENTIFIER.to_sym do
            target :less
            action :less, on: :click
          end
        end
        on :clear do
          controller IDENTIFIER.to_sym do
            target :clear
            action :clear, on: :click
            action :reach, on: %i[pointerenter focus]
            action :unreach, on: %i[pointerleave blur]
          end
        end
      end

      option :title, :string, doc: "The list's name, at the start of its header while the stack is open (Notifications)."
      option :side, :symbol, default: :top, doc: ":top or :bottom: the edge of the screen the stack stands on."
      option :align, :symbol, default: :end, doc: ":start, :center or :end: where along that edge it stands."
      option :offset, :integer, default: 16, doc: "How far the stack keeps from the edges of the screen, in px."
      option :labels, ActiveModel::Type::Value.new,
             doc: "The header buttons' words, { less: \"Show less\", clear: \"Clear\" } by default."
      option :expanded, :boolean, default: false,
                                  doc: "Keeps the stack a list, with no Show less in its header."
      option :gather, :boolean, default: true,
                                doc: "The page leans in towards a toast as it arrives and ripples as it lets go; false keeps it still."
      option :limit, :integer, default: 3, doc: "How many toasts show at once; the rest wait, their timers held."
      option :hotkey, :string, default: "F6", doc: "The key that moves focus to the newest toast."
      option :tint, :float, default: TINT,
                            doc: "The toasts' glass: how much tint covers the page, 0 to 1 (white on a light page, black on a dark one)."
      option :blur, :float, default: BLUR, doc: "The toasts' glass: how much the page is frosted, in px like CSS blur()."
      option :optics, ActiveModel::Type::Value.new,
             doc: "Fine tuning of the toasts' glass, the original's GlassOptics with snake_case keys, merged over the " \
                  "toasts' own (a line colour or opacity applies to dark glass too)."

      validates :side, inclusion: { in: SIDES }
      validates :align, inclusion: { in: ALIGNS }
      validates :tint, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
      validates :blur, numericality: { greater_than_or_equal_to: 0 }
      validates :offset, numericality: { greater_than_or_equal_to: 0 }

      part "liquid-glass-toast", "The stack: Poetry's toaster (role=region), fixed to its edge of the screen",
           states: {
             "data-side" => { condition: "always - side:", values: SIDES.map(&:to_s) },
             "data-align" => { condition: "always - align:", values: ALIGNS.map(&:to_s) },
             "data-listed" => { condition: "the stack is open as a list (pressed, focused, or expanded: true)" },
             "data-headed" => { condition: "the open list has two toasts or more: its header takes room" }
           }
      part "liquid-glass-toast-head", "The open list's header: its name and its two buttons",
           states: {
             "data-shown" => { condition: "the list is open with two toasts or more that stay" },
             "data-reaching" => { condition: "the pointer or the keyboard's focus is on the clear button" }
           }
      part "liquid-glass-toast-haze", "The header's frost, reaching past its row"
      part "liquid-glass-toast-haze-layer", "One layer of the frost, each more blurred than the one before"
      part "liquid-glass-toast-row", "The header's row: the name and the buttons"
      part "liquid-glass-toast-title", "The list's name"
      part "liquid-glass-toast-reveal", "A header button's face: its word and its icon, one over the other",
           states: { "data-at" => { condition: "always - when the word shows", values: %w[rest reach] } }
      part "liquid-glass-toast-word", "The word a header button shows"
      part "liquid-glass-toast-word-text", "The word itself, measured"
      part "liquid-glass-toast-mark", "The icon a header button shows"

      # The data: hash for a glass button (or any button) that shows a
      # templated toast with no round trip: Poetry's toast trigger, which
      # stamps the <template> with that id into the toaster (the one with
      # the id toaster:, or every toaster on the page).
      def self.trigger_data(template:, toaster: nil)
        { controller: "poetry--core--toast-trigger", action: "poetry--core--toast-trigger#fire",
          poetry__core__toast_trigger_template_value: template,
          poetry__core__toast_trigger_toaster_value: toaster.presence }.compact
      end

      # The stack: what the controller and the stylesheet read, beside its marker.
      def root_attributes
        super({ "data-side" => side.to_s, "data-align" => align.to_s, "data-liquid-glass-skip" => "",
                "data-listed" => ("" if expanded) }.compact)
      end

      private

      # Poetry's toaster as this item's root: its corner, its key and its limit, and this item's
      # slot, classes, controller and name through the identity: seam.
      def toaster_options
        root_attributes.except("data-component").symbolize_keys.merge(
          identity: self.class.component_title, position: :"#{side}-#{CORNERS[align.to_sym]}", hotkey: hotkey,
          limit: limit
        )
      end

      # The attributes each toast takes as it lands, to make it a glass host,
      # and those of the canvas the glass is drawn in.
      def glass_value
        given = (optics || {}).to_h.symbolize_keys
        dark = DARK.merge(given.slice(:border_color, :border_alpha)).merge((given[:dark] || {}).to_h.symbolize_keys)
        host = GLASS.host_data(material: :clear, tint: tint, blur: blur, swell: false, pull: false, slack: SLACK,
                               optics: OPTICS.merge(given.except(:dark)).merge(dark: dark))
        { host: flat(host), canvas: flat(GLASS.canvas_attributes) }.to_json
      end

      # A data: hash as the attributes it renders.
      def flat(attributes)
        attributes.each_with_object({}) do |(key, value), out|
          if key.to_s == "data" && value.is_a?(Hash)
            value.each { |name, given| out["data-#{name.to_s.dasherize}"] = given.to_s }
          elsif key.to_s.start_with?("data-", "aria-")
            out[key.to_s] = value.to_s
          else
            out["data-#{key.to_s.dasherize}"] = value.to_s
          end
        end
      end

      # The header's words.
      def word(key) = ((labels || {}).to_h.symbolize_keys[key].presence || LABELS[key]).to_s

      # The header: hidden (and inert) until the list opens.
      def head_attributes = element_attributes(:head, { "inert" => true })

      # A header button: Poetry's button in small glass, solid, held in place, named by its word.
      def head_button(part, key, icon, at)
        wiring = stimulus_attributes_for(part).symbolize_keys
        render(BUTTON.new(size: :sm, tint: 1, pull: false, label: word(key), **wiring)) { reveal(word(key), icon, at) }
      end

      # What a header button shows: its word and its icon one over the other, one of them at a time.
      def reveal(text, icon, at)
        element_tag(:span, **element_attributes(:reveal, { "data-at" => at.to_s })) do
          safe_join([
                      element_tag(:span, element_tag(:span, text, **element_attributes(:word_text)),
                                  **element_attributes(:word, { "aria-hidden" => "true" })),
                      element_tag(:span, helpers.poetry_icon(name: icon), **element_attributes(:mark, { "aria-hidden" => "true" }))
                    ])
        end
      end

      # Show less points towards the pile: up at the top of the screen, down at the bottom.
      def less_icon = side.to_sym == :top ? :"chevron-up" : :"chevron-down"
    end
  end
end
