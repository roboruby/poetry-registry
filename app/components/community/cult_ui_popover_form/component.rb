# frozen_string_literal: true

module Community
  module CultUiPopoverForm
    # A button that grows into a small form, in the original's 300 px
    # centred box. At rest it is the trigger (title:, "Feedback"); a click
    # grows a surface out of the trigger's box to width: by height: (364 by
    # 192 px), centred on the trigger, its corners going from 8 to 10 px
    # and the form scaling up inside it, on the original's layout
    # transition (0.45 s, cubic-bezier(0.4, 0, 0.1, 1)) with the trigger's
    # look crossfading to the panel's. Escape, a press outside, the chevron
    # in the panel's top notch (show_close_button:) or a finished send
    # shrinks it back the same way, and focus that was inside goes back to
    # the trigger. The field the block marks autofocus takes focus as it
    # opens; without one the panel itself does.
    #
    # The block is the form's content: the host's fields, and the parts it
    # calls on the yielded component, submit_button(text:) (the gradient
    # button whose words swap for a spinning loader while sending),
    # separator (the dashed line) and cut_outs (the notches at its ends). A
    # send is the form's own submit, or Cmd/Ctrl+Enter anywhere while open
    # when submit_shortcut: is true; the browser refuses it while a required
    # field is empty. The button shows its spinner at once. With url: the
    # form posts (a Turbo form submission) and success follows a successful
    # answer; without it nothing is posted and success follows 1.5 s later.
    # Success replaces the form with with_success, or a check,
    # success_title: and success_description:; 1.8 s later the surface
    # shrinks back and the form is reset. Events:
    # community--cult-ui-popover-form:submit (cancelable, detail.formData),
    # :success, :open and :close.
    #
    # open: renders it open. Give it an id: and a button with commandfor:
    # that id and command: "--toggle", "--open" or "--close" moves it; the
    # controller keeps aria-expanded on those buttons. A button with
    # command: "--scheme" and value: "light", "dark" or "system" sets the
    # page's colour scheme, as the original's theme example does, and wears
    # aria-pressed while its scheme is the chosen one.
    #
    # Adapted from cult-ui's popover-form (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version takes open/setOpen, showSuccess and its children as
    # openChild and successChild, and leaves the send to the page; here the
    # state is the controller's, the block is openChild, with_success is
    # successChild, and the send, its timing and the callbacks are url:,
    # the events and the commands.
    #
    # @example A feedback form that posts to the app
    #   <%= cult_ui_popover_form(url: feedback_path, show_close_button: true, submit_shortcut: true,
    #                            success_title: "Feedback Received") do |popover| %>
    #     <%= poetry_textarea(name: "feedback", placeholder: "Feedback", required: true, autofocus: true,
    #                         "aria-label": "Feedback", class: "h-32 resize-none border-0 shadow-none") %>
    #     <div class="relative flex h-12 items-center px-[10px]">
    #       <%= popover.separator %>
    #       <%= popover.cut_outs %>
    #       <%= popover.submit_button(text: "Submit") %>
    #     </div>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_popover_form

      CONTROLLER = :"community--cult-ui-popover-form"
      # The original's open size, in pixels; the stylesheet holds it too,
      # so only a size that differs is written on the root.
      SIZES = { width: 364, height: 192 }.freeze

      AGENT_RULES = [
        "The block is the form's content (the host's fields); call popover.submit_button(text:), " \
        "popover.separator and popover.cut_outs on the yielded component for the original's parts.",
        "url: is where the form posts; success shows once the post succeeds. Without url: nothing is posted " \
        "and success shows 1.5 s after the send. The surface closes and the form resets 1.8 s after success.",
        "Mark a field required for the browser to refuse an empty send, and autofocus for it to take focus " \
        "on open. submit_shortcut: true sends on Cmd/Ctrl+Enter while open.",
        "Give it an id: to drive it from a button: poetry_button(command: \"--toggle\", commandfor: id); " \
        "\"--open\", \"--close\", and \"--scheme\" with value: light|dark|system."
      ].freeze

      renders_one :success, doc: "Replaces the default success (the check, success_title: and success_description:)."

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :open
            value :width
            value :height
            value :post, from: :posts?
            value :shortcut, from: :submit_shortcut
            action :command, on: :command
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :trigger do
          controller CONTROLLER do
            target :trigger
            action :open, on: :click
          end
        end
        on(:surface) { controller(CONTROLLER) { target :surface } }
        on(:stage) { controller(CONTROLLER) { target :stage } }
        on :form do
          controller CONTROLLER do
            target :form
            action :submit, on: :submit
            action :posted, on: :"turbo:submit-end"
          end
        end
        on :close do
          controller CONTROLLER do
            action :close, on: :click
          end
        end
      end

      option :title, :string, doc: "The trigger's words, which name the panel too; \"Feedback\" when blank."
      option :width, :integer, default: SIZES[:width], doc: "The open panel's width in pixels, up to its container's."
      option :height, :integer, default: SIZES[:height], doc: "The open panel's height in pixels."
      option :show_close_button, :boolean, default: false,
                                           doc: "Draws a chevron in a notch at the panel's top centre that closes it; hidden in success."
      option :url, :string, doc: "Where the form posts; without it nothing is posted and success shows 1.5 s after a send."
      option :submit_shortcut, :boolean, default: false, doc: "Cmd/Ctrl+Enter sends the form while it is open."
      option :open, :boolean, default: false, doc: "Renders the panel open."
      option :success_title, :string, doc: "The default success's heading; \"Success\" when blank."
      option :success_description, :string, doc: "The default success's line; \"Thank you for your submission\" when blank."

      validate :known_sizes

      part "cult-ui-popover-form", "The root: the original's 300 px box, centring the trigger",
           states: {
             "data-open" => { condition: "always - open:, then the controller", values: %w[true false] },
             "data-state" => { condition: "always - idle, loading while sending, success after (controller-set)",
                               values: %w[idle loading success] }
           }
      part "cult-ui-popover-form-anchor", "The trigger's box, which the surface is centred on"
      part "cult-ui-popover-form-trigger", "The button that opens the panel; hidden while it is open"
      part "cult-ui-popover-form-surface", "The box that grows from the trigger's size to the panel's (role=dialog)"
      part "cult-ui-popover-form-face", "The trigger's look inside the surface, fading as the panel takes over"
      part "cult-ui-popover-form-title", "The trigger's words inside the surface, moving to the panel's top left"
      part "cult-ui-popover-form-panel", "The panel's look: muted, ringed, clipping the stage"
      part "cult-ui-popover-form-stage", "The panel's content at its open size, scaled with the surface"
      part "cult-ui-popover-form-notch", "The notch at the panel's top centre that holds the close chevron"
      part "cult-ui-popover-form-notch-shape", "The notch's drawing"
      part "cult-ui-popover-form-close", "The chevron button that closes the panel"
      part "cult-ui-popover-form-views", "Stacks the form and the success in one cell"
      part "cult-ui-popover-form-content", "The form's bordered card; it leaves when success comes"
      part "cult-ui-popover-form-form", "The form, a full-height column around the block"
      part "cult-ui-popover-form-success", "The success view (role=status)"
      part "cult-ui-popover-form-check", "The default success's check"
      part "cult-ui-popover-form-success-title", "The default success's heading"
      part "cult-ui-popover-form-success-description", "The default success's line"
      part "cult-ui-popover-form-submit", "submit_button: the gradient send button"
      part "cult-ui-popover-form-submit-label", "The send button's words, leaving downward while sending"
      part "cult-ui-popover-form-spinner", "The send button's loader, arriving from above while sending"
      part "cult-ui-popover-form-separator", "separator: the dashed line"
      part "cult-ui-popover-form-cut-out-left", "cut_outs: the notch at the line's left end"
      part "cult-ui-popover-form-cut-out-right", "cut_outs: the notch at the line's right end"

      # The root: the state, and a size that differs from the original's.
      def root_attributes
        attrs = super("data-open" => open.to_s, "data-state" => "idle")
        style = [ size_style, attrs["style"] ].compact_blank.join("; ")
        style.empty? ? attrs : attrs.merge("style" => style)
      end

      # The original's send button: a gradient pill whose words swap for a
      # spinning loader while the form sends. Call it in the block.
      #
      # @param text [String] the button's words; "Submit" when blank
      # @return [ActiveSupport::SafeBuffer]
      def submit_button(text: nil)
        label = element_tag(:span, text.presence || t("community.cult_ui_popover_form.submit", default: "Submit"),
                            **element_attributes(:submit_label))
        loader = render(Poetry::Ui::Icon::Component.new(name: :loader, class: css(:spinner_icon)))
        spinner = element_tag(:span, loader, **element_attributes(:spinner, { "aria-hidden" => "true" }))
        element_tag(:button, safe_join([ label, spinner ]), **element_attributes(:submit, { "type" => "submit" }))
      end

      # The original's dashed line, drawn across the top of the block's
      # footer row (a relative box). Call it in the block.
      #
      # @param width [Integer] its length in pixels
      # @return [ActiveSupport::SafeBuffer]
      def separator(width: 352)
        line = element_tag(:path, "", "d" => "M0 1H#{width.to_i}", "class" => css(:separator_line), "stroke-dasharray" => "4 4")
        element_tag(:svg, line, **element_attributes(:separator, {
                                                       "width" => width.to_i, "height" => 2, "viewBox" => "0 0 #{width.to_i} 2",
                                                       "fill" => "none", "aria-hidden" => "true", "focusable" => "false"
                                                     }))
      end

      # The original's two notches, at the left and right ends of the
      # separator, biting into the card's sides. Call it in the block,
      # beside separator.
      #
      # @return [ActiveSupport::SafeBuffer]
      def cut_outs
        safe_join(%i[cut_out_left cut_out_right].map do |side|
          element_tag(:div, notch_svg(width: 6, height: 12, stroke: 1), **element_attributes(side, { "aria-hidden" => "true" }))
        end)
      end

      # Whether the form posts to a url.
      # @api private
      def posts? = url.present?

      private

      def base_id = @base_id ||= poetry_instance_id("cult-ui-popover-form")

      def trigger_id = "#{base_id}-trigger"

      def surface_id = "#{base_id}-surface"

      def title_text = title.presence || t("community.cult_ui_popover_form.title", default: "Feedback")

      def trigger_attributes
        element_attributes(:trigger, { "id" => trigger_id, "type" => "button", "aria-haspopup" => "dialog",
                                       "aria-expanded" => open.to_s, "aria-controls" => surface_id })
      end

      def surface_attributes
        attrs = { "id" => surface_id, "role" => "dialog", "aria-labelledby" => trigger_id, "tabindex" => "-1" }
        attrs["inert"] = true unless open
        element_attributes(:surface, attrs)
      end

      def form_attributes = element_attributes(:form)

      # The chevron in its notch, at the panel's top centre.
      def notch
        chevron = render(Poetry::Ui::Icon::Component.new(name: :"chevron-up", class: css(:close_icon)))
        close = element_tag(:button, chevron, **element_attributes(:close, {
                                                                     "type" => "button",
                                                                     "aria-label" => t("community.cult_ui_popover_form.close", default: "Close")
                                                                   }))
        shape = notch_svg(width: 12, height: 22, stroke: 0.6, **element_attributes(:notch_shape, { "aria-hidden" => "true" }))
        element_tag(:div, safe_join([ close, shape ]), **element_attributes(:notch))
      end

      # The original's half disc in the panel's colour with its edge in the
      # border's, on a 6 by 12 grid stretched to the box given.
      def notch_svg(width:, height:, stroke:, **attrs)
        fill = element_tag(:path, "", "d" => "M0 2C0.656613 2 1.30679 2.10346 1.91341 2.30448C2.52005 2.5055 3.07124 2.80014 " \
                                             "3.53554 3.17157C3.99982 3.54301 4.36812 3.98396 4.6194 4.46927C4.87067 4.95457 5 " \
                                             "5.47471 5 6C5 6.52529 4.87067 7.04543 4.6194 7.53073C4.36812 8.01604 3.99982 " \
                                             "8.45699 3.53554 8.82843C3.07124 9.19986 2.52005 9.4945 1.91341 9.69552C1.30679 " \
                                             "9.89654 0.656613 10 0 10V6V2Z",
                                      "class" => css(:cut_out_fill))
        edge = element_tag(:path, "", "d" => "M1 12V10C2.06087 10 3.07828 9.57857 3.82843 8.82843C4.57857 8.07828 5 7.06087 " \
                                             "5 6C5 4.93913 4.57857 3.92172 3.82843 3.17157C3.07828 2.42143 2.06087 2 1 2V0",
                                      "class" => css(:cut_out_edge), "stroke-width" => stroke, "stroke-linejoin" => "round")
        element_tag(:svg, safe_join([ fill, edge ]), **{ "width" => width, "height" => height, "viewBox" => "0 0 6 12",
                                                         "fill" => "none", "preserveAspectRatio" => "none",
                                                         "aria-hidden" => "true", "focusable" => "false" }.merge(attrs))
      end

      # The original's success: a check, a heading and a line.
      def default_success
        safe_join([
                    check,
                    element_tag(:h3, success_title.presence || t("community.cult_ui_popover_form.success_title", default: "Success"),
                                **element_attributes(:success_title)),
                    element_tag(:p, success_description.presence ||
                                    t("community.cult_ui_popover_form.success_description", default: "Thank you for your submission"),
                                **element_attributes(:success_description))
                  ])
      end

      # The original's check in a tinted ring, drawn in the primary colour.
      def check
        ring = "M27.6 16C27.6 17.5234 27.3 19.0318 26.717 20.4392C26.1341 21.8465 25.2796 23.1253 24.2025 24.2025C23.1253 " \
               "25.2796 21.8465 26.1341 20.4392 26.717C19.0318 27.3 17.5234 27.6 16 27.6C14.4767 27.6 12.9683 27.3 11.5609 " \
               "26.717C10.1535 26.1341 8.87475 25.2796 7.79759 24.2025C6.72043 23.1253 5.86598 21.8465 5.28302 20.4392C4.70007 " \
               "19.0318 4.40002 17.5234 4.40002 16C4.40002 12.9235 5.62216 9.97301 7.79759 7.79759C9.97301 5.62216 12.9235 " \
               "4.40002 16 4.40002C19.0765 4.40002 22.027 5.62216 24.2025 7.79759C26.3779 9.97301 27.6 12.9235 27.6 16Z"
        disc = element_tag(:path, "", "d" => ring, "fill" => "currentColor", "fill-opacity" => "0.16")
        mark = element_tag(:path, "", "d" => "M12.1334 16.9667L15.0334 19.8667L19.8667 13.1#{ring}", "stroke" => "currentColor",
                                      "stroke-width" => "2.4", "stroke-linecap" => "round", "stroke-linejoin" => "round")
        element_tag(:svg, safe_join([ disc, mark ]), **element_attributes(:check, {
                                                                           "width" => 32, "height" => 32, "viewBox" => "0 0 32 32",
                                                                           "fill" => "none", "aria-hidden" => "true", "focusable" => "false"
                                                                         }))
      end

      # The sizes that differ from the original's, as the custom properties
      # the stylesheet reads. The controller writes them too, which a
      # content security policy allows.
      def size_style
        SIZES.filter_map do |key, default|
          given = public_send(key).to_i
          "--cult-ui-popover-form-#{key}: #{given}px" unless given == default
        end.join("; ").presence
      end

      def known_sizes
        SIZES.each_key { |key| errors.add(key, "must be above 0") unless public_send(key).to_i.positive? }
      end
    end
  end
end
