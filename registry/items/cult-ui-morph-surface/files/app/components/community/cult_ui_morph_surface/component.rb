# frozen_string_literal: true

module Community
  module CultUiMorphSurface
    # A pill that morphs into a small feedback form. At rest it is a 360 by
    # 44 bar: a dot, the surface's title and a trigger. A click anywhere on
    # it, or Enter on the trigger, springs it open to 360 by 200 (stiffness
    # 550, damping 45, mass 0.7) with its corners going from 20 to 14 px,
    # fades the form in on the same spring and moves focus into the field;
    # the dot travels from the bar to the form's corner and shrinks from 20
    # to 8 px on its own spring (350, 35). Escape in the field, a press that
    # starts and ends outside, or a send closes it again, 80 ms later, and
    # the dot travels back. Cmd+Enter sends; a blank field is refused. After
    # a send a check springs into the dot (500, 22) and leaves 1.5 s later.
    # animation_speed: divides every stiffness, so 2 is slower.
    #
    # With url: the form posts the field, named name:, and the surface
    # closes and shows the check once the post succeeds (a Turbo form
    # submission); without it the controller holds the post back and shows
    # the check at once. A send first dispatches
    # community--cult-ui-morph-surface:submit with detail.message (cancel it
    # to keep the post back); :open, :close and :success follow the state.
    # open: renders it open; a button with commandfor: the surface's id and
    # command: "--toggle", "--open" or "--close" moves it, and the
    # controller keeps aria-expanded on every such button.
    #
    # Adapted from cult-ui's morph-surface (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version takes onSubmit, onOpen, onClose and onSuccess callbacks, an
    # isOpen/onOpenChange pair and render props; here they are url:, the
    # events, open: with the command buttons, and the trigger_icon slot.
    #
    # @example A feedback surface that posts to the app
    #   <%= cult_ui_morph_surface(url: feedback_path, trigger_label: "Send Feedback",
    #                             placeholder: "Share your thoughts...") %>
    # @example Opened and closed by a button of the page's own
    #   <%= poetry_button(command: "--toggle", commandfor: "feedback-surface") { "Feedback" } %>
    #   <%= cult_ui_morph_surface(id: "feedback-surface") do |surface| %>
    #     <% surface.with_trigger_icon { poetry_icon(name: :"circle-help", class: "size-4") } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_morph_surface

      CONTROLLER = :"community--cult-ui-morph-surface"
      # The original's sizes, in pixels; the stylesheet holds them too, so
      # only a size that differs is written on the root.
      SIZES = { collapsed_width: 360, collapsed_height: 44, expanded_width: 360, expanded_height: 200 }.freeze

      AGENT_RULES = [
        "url: is where the form posts the field (named name:, \"message\"); the surface shows its check once " \
        "the post succeeds. Without url: nothing is posted and the check shows at once.",
        "A send dispatches community--cult-ui-morph-surface:submit with detail.message, cancelable; :open, :close " \
        "and :success follow. Cmd+Enter in the field sends.",
        "Give it an id: to drive it from a button: poetry_button(command: \"--toggle\", commandfor: id); \"--open\" " \
        "and \"--close\" too. The controller writes aria-expanded on those buttons.",
        "collapsed_width: takes a number of pixels or \"auto\" (the bar's own width); the other sizes are pixels."
      ].freeze

      renders_one :trigger_icon, doc: "An icon before the trigger's label (poetry_icon, size-4)."

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :open
            value :speed, from: :animation_speed
            value :post, from: :posts?
            action :command, on: :command
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :panel do
          controller CONTROLLER do
            target :panel
            action :open, on: :click
          end
        end
        on(:dock) { controller(CONTROLLER) { target :dock } }
        on(:dot) { controller(CONTROLLER) { target :dot } }
        on(:trigger) { controller(CONTROLLER) { target :trigger } }
        on :form do
          controller CONTROLLER do
            target :form
            action :submit, on: :submit
            action :posted, on: :"turbo:submit-end"
          end
        end
        on :field do
          controller CONTROLLER do
            target :field
            action :keydown, on: :keydown
          end
        end
        on(:submit) { controller(CONTROLLER) { target :submit } }
        on(:form_dot) { controller(CONTROLLER) { target :form_dot } }
      end

      option :collapsed_width, ActiveModel::Type::Value.new, default: SIZES[:collapsed_width],
                                                              doc: "The bar's width in pixels, or \"auto\" for its content's."
      option :collapsed_height, :integer, default: SIZES[:collapsed_height], doc: "The bar's height in pixels."
      option :expanded_width, :integer, default: SIZES[:expanded_width],
                                        doc: "The open form's width in pixels; the root takes it too, up to its container's."
      option :expanded_height, :integer, default: SIZES[:expanded_height], doc: "The open form's height in pixels; the root takes it too."
      option :animation_speed, :float, default: 1.0, doc: "Divides every spring's stiffness: 2 is slower, 0.5 quicker."
      option :open, :boolean, default: false, doc: "Renders the surface open."
      option :url, :string, doc: "Where the form posts the field; without it nothing is posted and the check shows at once."
      option :name, :string, default: "message", doc: "The field's param key."
      option :title, :string, doc: "The words beside the dot; \"Morph Surface\" when blank."
      option :trigger_label, :string, doc: "The trigger's words, also the form's label; \"Feedback\" when blank."
      option :placeholder, :string, doc: "The field's hint; \"What's on your mind?\" when blank."
      option :trigger_class, :string, doc: "Classes for the trigger."
      option :content_class, :string, doc: "Classes for the form."

      validate :known_values

      part "cult-ui-morph-surface", "The root: the open size's box, with the bar at its foot",
           states: {
             "data-open" => { condition: "always - open:, then the controller", values: %w[true false] },
             "data-success" => { condition: "always - true for 1.5 s after a send (controller-set)", values: %w[true false] }
           }
      part "cult-ui-morph-surface-panel", "The surface that morphs between the bar and the form; a click opens it"
      part "cult-ui-morph-surface-dock", "The bar's row at the surface's foot; inert while open, under the form"
      part "cult-ui-morph-surface-row", "The dot and title beside the trigger"
      part "cult-ui-morph-surface-brand", "The dot and the title"
      part "cult-ui-morph-surface-dot", "The bar's 20 px dot, hidden while open; the check shows in it"
      part "cult-ui-morph-surface-check", "The check that springs into the dot after a send"
      part "cult-ui-morph-surface-title", "The words beside the dot"
      part "cult-ui-morph-surface-trigger", "The button that opens the surface"
      part "cult-ui-morph-surface-trigger-icon", "The trigger_icon slot's box"
      part "cult-ui-morph-surface-trigger-label", "The trigger's words"
      part "cult-ui-morph-surface-form", "The form, the open size, at the surface's foot"
      part "cult-ui-morph-surface-content", "The form's content: it fades in and out with the surface"
      part "cult-ui-morph-surface-header", "The label beside the send button"
      part "cult-ui-morph-surface-label", "The field's label: the trigger's words"
      part "cult-ui-morph-surface-submit", "The send button, drawn as two key caps"
      part "cult-ui-morph-surface-kbd", "One key cap"
      part "cult-ui-morph-surface-field", "The textarea, required"
      part "cult-ui-morph-surface-form-dot", "The form's 8 px dot, which the bar's dot travels to"

      # The root: the state, and any size that differs from the original's.
      def root_attributes
        attrs = super("data-open" => open.to_s, "data-success" => "false")
        style = [ size_style, attrs["style"] ].compact_blank.join("; ")
        style.empty? ? attrs : attrs.merge("style" => style)
      end

      # Whether the form posts to a url.
      # @api private
      def posts? = url.present?

      private

      def base_id = @base_id ||= poetry_instance_id("cult-ui-morph-surface")

      def field_id = "#{base_id}-field"

      def form_id = "#{base_id}-form"

      def title_text = title.presence || t("community.cult_ui_morph_surface.title", default: "Morph Surface")

      def trigger_text = trigger_label.presence || t("community.cult_ui_morph_surface.trigger", default: "Feedback")

      def placeholder_text = placeholder.presence || t("community.cult_ui_morph_surface.placeholder", default: "What's on your mind?")

      def dock_attributes
        element_attributes(:dock, open ? { "inert" => true } : {})
      end

      def trigger_attributes
        element_attributes(:trigger, { "type" => "button", "aria-expanded" => open.to_s, "aria-controls" => form_id,
                                       "class" => classnames(css(:trigger), trigger_class) })
      end

      def form_attributes
        element_attributes(:form, { "id" => form_id, "class" => classnames(css(:form), content_class) })
      end

      def field_attributes
        element_attributes(:field, { "id" => field_id, "placeholder" => placeholder_text, "required" => true,
                                     "spellcheck" => "false" })
      end

      # The original's check, drawn in the dot's ink.
      def check
        path = element_tag(:path, "", "d" => "M5 13L9 17L19 7", "stroke" => "currentColor", "stroke-width" => "2",
                                      "stroke-linecap" => "round", "stroke-linejoin" => "round")
        element_tag(:svg, path, **element_attributes(:check, { "viewBox" => "0 0 24 24", "fill" => "none",
                                                               "aria-hidden" => "true", "focusable" => "false" }))
      end

      # The sizes that differ from the original's, as the custom properties
      # the stylesheet reads.
      def size_style
        SIZES.filter_map do |key, default|
          given = public_send(key)
          next if given.to_s == default.to_s

          "--cult-ui-morph-surface-#{key.to_s.tr("_", "-")}: #{auto?(given) ? "auto" : "#{given.to_i}px"}"
        end.join("; ").presence
      end

      def auto?(value) = value.to_s == "auto"

      def known_values
        unless auto?(collapsed_width) || collapsed_width.to_s.match?(/\A\d+(\.\d+)?\z/)
          errors.add(:collapsed_width, "is a number of pixels or \"auto\"")
        end
        %i[collapsed_height expanded_width expanded_height].each do |key|
          errors.add(key, "must be above 0") unless public_send(key).to_i.positive?
        end
        errors.add(:animation_speed, "must be above 0") unless animation_speed.to_f.positive?
      end
    end
  end
end
