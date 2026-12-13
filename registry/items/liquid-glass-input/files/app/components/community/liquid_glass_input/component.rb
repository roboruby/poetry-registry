# frozen_string_literal: true

module Community
  module LiquidGlassInput
    # A text field of liquid glass whose clear button is a droplet of it.
    # Type, and the clear button pinches off the field's end as a droplet,
    # the body pulling back to make room; clear it, and the droplet melts
    # back in. A value that fails its check (required:, type: "email",
    # pattern:) shakes the field from side to side, and its message rises
    # in under it as a pill that goes up and out two seconds later.
    #
    # The field is Poetry's input group, as the glass's host, around
    # Poetry's input: start: and end: sit inside the glass beside the text
    # as its addons. class: (and style:) go to the glass; every other
    # keyword (id:, aria:, data:, required:, autocomplete:, pattern: and
    # the rest) goes to the input, so a poetry_field's control_attributes
    # name it, describe it and mark it invalid. Inside a poetry_field the
    # whole field shakes, its label with it. with_error(match:) is a
    # message (GlassInputError in the original): a visually hidden line
    # that describes the input while the value fails that check, and the
    # pill that pictures it.
    #
    # The server renders the finished field: a frosted, translucent pill
    # with a hairline and a soft shadow, and the clear button already out
    # when the field has a value. The glass (liquid-glass-liquid-glass's
    # controller) takes over once its first frame is drawn; without WebGL2
    # the CSS look stays and the clear button sits at its end.
    #
    # Adapted from Liquid Glass's GlassInput and GlassInputError (MIT,
    # Copyright (c) 2026 Bilal Abdullah Gürşen),
    # https://github.com/bilalgursen/liquid-glass. The glass is
    # liquid-glass-liquid-glass, composed through its seam.
    #
    # @example An email field with a clear button
    #   <%= liquid_glass_input(type: "email", name: "email", placeholder: "Email", clear_label: "Clear email", "aria-label": "Email") %>
    # @example Fixed words beside the text, and a value
    #   <%= liquid_glass_input(start: "https://", value: "example.com", name: "website", "aria-label": "Website") %>
    # @example In a poetry_field, with its messages
    #   <%= poetry_field(id: "email", label_text: "Email") do |field| %>
    #     <%= liquid_glass_input(type: "email", name: "email", required: true, **field.control_attributes) do |input| %>
    #       <% input.with_error(match: :value_missing) { "Enter your email address." } %>
    #       <% input.with_error(match: :type_mismatch) { "Enter a valid email address." } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_input

      GLASS = Community::LiquidGlassLiquidGlass::Component
      MATERIALS = %i[clear tinted].freeze
      SIZES = %i[sm md lg].freeze
      # The caller's attributes the glass keeps; every other one is the input's.
      WRAPPER_KEYS = %w[class style].freeze
      # The validity flags a message may match (ValidityState's, in snake_case).
      VALIDITY = %i[value_missing type_mismatch pattern_mismatch too_long too_short range_underflow
                    range_overflow step_mismatch bad_input custom_error].freeze

      # Search's field glass, as the original gives it: Button's glass with a
      # frosted face that takes a quarter of the kit's light, a hairline of
      # dark on its very edge, vivid colour through it and Card's shadow.
      OPTICS = {
        outline_color: "#000000", outline_alpha: 0.13, outline_width: 0.85, inner: 0.25, reflection: 0.25,
        caustic: 0.25, rim: 0.75, mirror: 0.25, saturation: 2, shadow: 1.74, shadow_softness: 4.17,
        shadow_offset: 1.82, shadow_flush: true
      }.freeze

      AGENT_RULES = [
        "class: sizes the glass (w-72 unless a w-* class is given); every other keyword, id: and aria: included, " \
        "goes to the input: spread a poetry_field's control_attributes into it.",
        "start: and end: are short content inside the glass beside the text (text such as https:// or a poetry_icon).",
        "Messages are input.with_error(match: :value_missing) { ... }, one per validity flag; they show when a " \
        "submit fails that check, never a bare red line.",
        "It is clear glass: put it over something to bend (a picture, colour, a grid), not on a flat card."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--liquid-glass-input" do
            register
            value :shake, from: :shake_flag
            action :press, on: :mousedown
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :input do
          controller :"community--liquid-glass-input" do
            target :input
            action :changed, on: :input
            action :failed, on: :invalid
          end
        end
        on :clear do
          controller :"community--liquid-glass-input" do
            target :clear
            action :clear, on: :click
          end
        end
        on :error do
          controller(:"community--liquid-glass-input") { target :error }
        end
      end

      renders_many :errors,
                   doc: "A message, as the block: match: is the validity flag it answers (:value_missing, " \
                        ":type_mismatch, :pattern_mismatch, ...), true for the field marked invalid by the server, or " \
                        "nil for any failed check; hide_after: is how long its pill stays in ms (2000; 0 keeps it " \
                        "while the value is wrong); class: goes on the pill.",
                   renders: lambda { |match: nil, hide_after: 2000, **attrs, &block|
                     raise ArgumentError, "liquid_glass_input with_error needs its message as a block" unless block

                     error_list << { match: match, hide_after: hide_after.to_i, pill_class: attrs[:class], block: block }
                     nil
                   }

      style :material, default: :clear, required: true, variants: MATERIALS,
                       doc: ":clear frosts and bends what is behind; :tinted is painted in the field's own bg-* class."
      style :size, default: :md, required: true, variants: SIZES, doc: ":sm, :md or :lg: 32, 40 or 48 px tall."

      option :type, :string, default: "text", doc: "The input's native type (text, email, url, search, ...)."
      option :name, :string, doc: "The submitted param name."
      option :value, :string, doc: "The value it starts with; with one, the clear button is out from the first paint."
      option :placeholder, :string, doc: "Native placeholder text: not a substitute for a label."
      option :disabled, :boolean, default: false, doc: "Disables the input; the field fades and the clear button stays in."
      option :start, ActiveModel::Type::Value.new,
             doc: "Inside the glass, before the text: text such as https://, or a poetry_icon. Not part of the value."
      option :end, ActiveModel::Type::Value.new,
             doc: "Inside the glass, after the text and before the clear button: text such as .com, or a poetry_icon."
      option :clearable, :boolean, default: true,
                                   doc: "A clear button that pinches off the field's end as a droplet while there is text."
      option :clear_label, :string, default: "Clear", doc: "The clear button's accessible name, in the page's language."
      option :shake, :boolean, default: true,
                               doc: "Shakes when the value fails its check; inside a poetry_field the whole field shakes."
      option :tint, :float, default: 0.74, doc: "Clear glass: how much tint covers the backdrop, 0 to 1."
      option :blur, :float, default: 3.5, doc: "Clear glass: how much the backdrop is frosted, in px like CSS blur()."
      option :optics, ActiveModel::Type::Value.new,
             doc: "Fine tuning, the original's GlassOptics with snake_case keys (border_alpha:, shadow:, " \
                  "dark: { tint_color: } ...), merged over the field's own."
      option :input_class, :string, doc: "Classes for the native input inside."

      validates :tint, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
      validates :blur, numericality: { greater_than_or_equal_to: 0 }

      part "liquid-glass-input", "The field: Poetry's input group as the glass's host",
           states: {
             "data-material" => { condition: "always - material:", values: MATERIALS.map(&:to_s) },
             "data-size" => { condition: "always - size:", values: SIZES.map(&:to_s) },
             "data-droplet" => { condition: "clearable - apart while there is text to clear (controller-written " \
                                            "after the first paint), else merged", values: %w[apart merged] },
             "data-liquid-glass-ready" => { condition: "once the glass's first frame is drawn" },
             "data-liquid-glass-tone" => { condition: "clear glass, once measured: the colour it ends up",
                                           values: %w[light dark] }
           }
      part "liquid-glass-input-room", "The room the droplet takes from the text while it is out"
      part "liquid-glass-input-clear", "The clear button, riding in the droplet at the field's end"
      part "liquid-glass-input-cross", "The clear button's cross, which comes in out of a blur"
      part "liquid-glass-input-errors", "The messages, laid under the field; they take no room"
      part "liquid-glass-input-error", "One message: its validity flag and its stay",
           states: {
             "data-match" => "the validity flag it answers (valueMissing ...), true, or empty for any",
             "data-shown" => "while its pill is in (controller-written)"
           }
      part "liquid-glass-input-message", "The message for screen readers, there while the value fails its check"
      part "liquid-glass-input-pills", "Where the pills lie, one over the other"
      part "liquid-glass-input-pill", "The message's pill, cloned from its template on each failed check"

      # The root keeps the caller's class and style: every other attribute is the input's.
      def html_attributes
        Poetry::Core::HTML::Attributes.new(super.to_h.slice(*WRAPPER_KEYS)).tap do |attributes|
          attributes.classname_merger = @html_attributes.classname_merger
        end
      end

      # The glass's host: its material, size and droplet, and the core's controller and values.
      def root_attributes
        super({ "data-material" => material.to_s, "data-size" => size.to_s, "data-droplet" => droplet_state,
                data: GLASS.host_data(**glass_options) }.compact)
      end

      private

      def error_list = @error_list ||= []

      def shake_flag = shake == true

      def passed = @passed ||= @html_attributes.to_attributes.except(*WRAPPER_KEYS)

      def readonly? = passed.key?("readonly")

      # Whether the clear button is out on the first paint: a value to clear, in a field that can be edited.
      def out? = clearable && value.present? && !disabled && !readonly?

      def droplet_state = (out? ? "apart" : "merged" if clearable)

      # GlassLayer's props as the field gives them: still under the pointer, the field's optics under the caller's.
      def glass_options
        given = (optics || {}).to_h.symbolize_keys
        { material: material, tint: tint, blur: blur, swell: false,
          droplet: clearable ? droplet_state.to_sym : :none, optics: OPTICS.merge(given) }
      end

      # Poetry's input group, as this item's root and the glass's host.
      def group_options
        root_attributes.except("data-component").symbolize_keys.merge(identity: self.class.component_title)
      end

      # Poetry's input inside the group: the caller's attributes, this item's wiring and classes.
      def input_options
        own = element_attributes(:input, { "data-slot" => "input-group-control", "class" => classnames(css(:input), input_class) })
        Poetry::Core::HTML::Attributes.merged(own, passed).symbolize_keys.merge(
          type: type, name: name, value: value.presence, placeholder: placeholder.presence, disabled: disabled
        )
      end

      # An addon beside the text, through Poetry's input group.
      def addon(side, given)
        return if given.blank?

        helpers.poetry_input_group_addon(align: :"inline-#{side}", class: css(:addon)) { given }
      end

      def start_content = start

      def end_content = public_send(:end)

      def clear_attributes
        element_attributes(:clear, {
                             "type" => "button", "class" => classnames(css(:clear), css(:"clear_#{size}")),
                             "aria-label" => clear_label, "aria-hidden" => (out? ? nil : "true"),
                             "tabindex" => (out? ? nil : "-1"), "data-liquid-glass-drop" => ""
                           }.compact)
      end

      # The original's cross: two strokes, round at their ends.
      def cross
        path = element_tag(:path, "", d: "M7 7l10 10M17 7 7 17")
        svg = element_tag(:svg, path, viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": "2.25",
                                      "stroke-linecap": "round", "aria-hidden": "true")
        element_tag(:span, svg, **element_attributes(:cross, { "aria-hidden" => "true" }))
      end

      # The messages' ids follow the input's own id, so a page renders the same ids every time.
      def error_base = @error_base ||= poetry_instance_id("liquid-glass-input")

      def errors_markup
        rendered = error_list.each_with_index.map do |error, index|
          message = capture(&error[:block])
          element_tag(:div, **element_attributes(:error, error_data(error))) do
            safe_join([
                        element_tag(:p, message, **element_attributes(:message, { "id" => "#{error_base}-error-#{index}", "hidden" => true })),
                        element_tag(:div, "", **element_attributes(:pills, { "aria-hidden" => "true" })),
                        element_tag(:template, element_tag(:span, message, **element_attributes(:pill, { "class" => classnames(css(:pill), error[:pill_class]) })))
                      ])
          end
        end
        element_tag(:div, safe_join(rendered), **element_attributes(:errors))
      end

      def error_data(error)
        match = error[:match]
        flag = case match
        when true, "true" then "true"
        when nil, false, "" then ""
        else
                 name = match.to_s.underscore.to_sym
                 raise ArgumentError, "with_error match: #{match.inspect} is not a validity flag (#{VALIDITY.join(", ")})" unless VALIDITY.include?(name)

                 name.to_s.camelize(:lower)
        end
        { "data-match" => flag, "data-hide-after" => error[:hide_after].to_s }
      end
    end
  end
end
