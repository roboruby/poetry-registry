# frozen_string_literal: true

module Community
  module AstryxComponentResizeHandle
    # A window splitter that sizes one region, named by controls:, beside
    # content that takes the rest: a thin focusable separator with a wider
    # invisible grab zone centred on it and a 3px pill grip beside it. A
    # pointer drag, the arrow keys (10px, 50px with Shift, from snap to
    # snap with snaps:), Home and End size the region between its minimum
    # and maximum; with collapsible: true a lift below collapsed_size:,
    # Enter or a double-click collapse it to 0 and bring it back to the size
    # it had. The region is sized in pixels; a size may also be a share of
    # the window or of a container, with one pixel floor or ceiling. With
    # auto_save_id: the size and the collapse state survive a reload in
    # localStorage.
    #
    # The server writes the region's starting size as a rule in a <style>
    # block carrying the page's Content Security Policy nonce, so the first
    # paint has it, and the separator's value. A Stimulus controller then
    # owns the size: it writes the region's width (or height) as it
    # changes, marks a collapsed region inert after moving focus out of it
    # to the handle, keeps aria-valuenow with the size and dispatches
    # community--astryx-component-resize-handle:resize, :collapse and
    # :expand. Buttons command it with command: "--collapse", "--expand"
    # or "--resize" (value: pixels) and commandfor: the handle's id.
    #
    # Adapted from Astryx's ResizeHandle and useResizable (MIT, Copyright
    # (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Resizable/ at v0.7.22: ResizeHandle.tsx,
    # useResizable.ts, createResizable.ts, resizableModel.ts,
    # resizeGesture.ts, separatorAttributes.ts and utils.ts. The original
    # is a hook whose output a handle and a panel share; here the handle
    # names the element it sizes and carries the hook's options.
    #
    # @example A side panel, collapsible (in an Astryx layout's with_start, the panel is its layout panel)
    #   <div class="flex h-96">
    #     <nav id="files" aria-label="Files" class="overflow-auto p-2">...</nav>
    #     <%= astryx_component_resize_handle(controls: "files", divider: true, always_visible: false,
    #           default_size: 256, min_size: 160, max_size: 400, collapsible: true, collapsed_size: 50,
    #           label: "Resize file explorer") %>
    #     <main class="min-w-0 flex-1 p-4">...</main>
    #   </div>
    # @example Any element beside free content
    #   <div class="flex">
    #     <div id="preview" class="rounded-xl border p-4">Invoice INV-2041</div>
    #     <%= astryx_component_resize_handle(controls: "preview", default_size: 320, min_size: 240, max_size: 480,
    #                                        label: "Resize invoice preview") %>
    #     <p class="min-w-0 flex-1 p-4">Line items, payments and notes.</p>
    #   </div>
    # @example A share of a container with a pixel floor
    #   <%= astryx_component_resize_handle(controls: "sidebar", container: "workspace",
    #                                      default_size: { percent: 40, min: 333 }) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_resize_handle

      DIRECTIONS = %i[horizontal vertical].freeze
      PLACEMENTS = %i[auto start end center].freeze
      # The original's words for its name and its collapsed value.
      LABEL = "Resize handle"
      COLLAPSED_LABEL = "Collapsed"
      DEFAULT_SIZE = 250
      DEFAULT_MIN = 50
      DEFAULT_COLLAPSED_SIZE = 40
      # The basis a percentage resolves against on the server, as the
      # original's server render does.
      SERVER_BASIS = 1200
      # An id the stylesheet can name as it is.
      ID = /\A[A-Za-z][\w-]*\z/
      PX = /\A(\d+(?:\.\d+)?)px\z/
      PERCENT = /\A(\d+(?:\.\d+)?)%\z/

      AGENT_RULES = [
        "controls: is the id of the element the handle sizes; put the handle right beside it, after it " \
        "(before it with reversed: true for a region at the end), in the same flex row or column.",
        "Do not give the region a width (or a height for direction: :vertical): the handle owns it. " \
        "In an Astryx layout, leave the layout panel's width: unset.",
        "Sizes are pixels (320, \"320px\"), \"40%\", or { percent: 40, min: 333 } / { percent: 10, max: 400 }; " \
        "a percentage is a share of the window, or of container: (an id).",
        "collapsible: true lets a drag released under collapsed_size:, Enter or a double-click collapse the region to 0.",
        "Give each handle its own label: when a page has more than one (\"Resize sidebar\", \"Resize terminal\")."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-resize-handle" do
            register
            value :direction, from: :direction_name
            value :reversed
            value :disabled
            value :default_size, from: :default_spec
            value :min_size, from: :min_spec
            value :max_size, from: :max_spec
            value :collapsible
            value :collapsed_size, from: :collapse_threshold
            value :collapsed, from: :collapsed?
            value :snaps, from: :snap_points
            value :auto_save_id, if: :saves?
            value :container, if: :container?
            value :collapsed_label, from: :collapsed_text
            value :pill_placement, from: :placement_name
            action :keydown, on: :keydown
            action :double_click, on: :dblclick
            action :pointer_down, on: :pointerdown
            action :pointer_move, on: :pointermove
            action :pointer_up, on: :pointerup
            action :pointer_cancel, on: %i[pointercancel lostpointercapture]
            action :command, on: :command
            action :morphed, on: :"turbo:morph-element"
          end
        end
      end

      option :controls, :string, doc: "The id of the element the handle sizes (its aria-controls). Required."
      option :direction, :symbol, default: :horizontal,
                                  doc: ":horizontal sizes a width (a handle between side-by-side regions); :vertical a height."
      option :reversed, :boolean, default: false,
                                  doc: "The region is after the handle (an end or bottom panel): a drag toward the start grows it."
      option :disabled, :boolean, default: false, doc: "Refuses drags and keys; keeps its tab stop and says it is disabled."
      option :divider, :boolean, default: false, doc: "Draws a 1px line through the handle, for regions on one background."
      option :always_visible, :boolean, default: true,
                                        doc: "Shows the pill at rest; false shows it only on hover, focus and drag."
      option :pill_placement, :symbol, default: :auto,
                                       doc: "Which side of the line the pill sits on: :start, :end, :center, or :auto " \
                                            "(the region's side, the other while it is collapsed)."
      option :label, :string, default: LABEL, doc: "The separator's accessible name."
      option :collapsed_label, :string, default: COLLAPSED_LABEL, doc: "What the separator announces while the region is collapsed."
      option :default_size, ActiveModel::Type::Value.new, default: DEFAULT_SIZE,
                                                          doc: "The starting size: pixels, \"40%\", or { percent:, min: } / { percent:, max: }. " \
                                                               "A percentage resolves once."
      option :min_size, ActiveModel::Type::Value.new, default: DEFAULT_MIN, doc: "The minimum, in the same forms; a percentage follows its basis."
      option :max_size, ActiveModel::Type::Value.new, doc: "The maximum, in the same forms; unbounded when unset."
      option :collapsible, :boolean, default: false, doc: "Lets the region collapse to 0."
      option :collapsed_size, :float, default: DEFAULT_COLLAPSED_SIZE,
                                      doc: "Pixels under which a released drag or a key step collapses the region."
      option :collapsed, :boolean, default: false, doc: "Starts collapsed (with collapsible:). A saved state wins."
      option :snaps, ActiveModel::Type::Value.new, default: [].freeze,
                                                   doc: "Pixel sizes the region rests on; the arrows move from one to the next."
      option :auto_save_id, :string, doc: "The localStorage key that keeps the size and the collapse state across reloads."
      option :container, :string, doc: "The id of the element a percentage is a share of; the window without it."

      validates :controls, presence: true, format: { with: ID }
      validates :direction, inclusion: { in: DIRECTIONS }
      validates :pill_placement, inclusion: { in: PLACEMENTS }
      validates :container, format: { with: ID }, allow_nil: true
      validates :collapsed_size, numericality: { greater_than_or_equal_to: 0 }

      part "astryx-component-resize-handle", "The separator: a 1px line with a divider, else 0px, focusable",
           states: {
             "data-direction" => { condition: "always", values: DIRECTIONS.map(&:to_s) },
             "data-divider" => "set with divider: - the line is drawn",
             "data-always-visible" => "set when always_visible: (the default) - the pill shows at rest",
             "data-pill" => { condition: "the side the pill sits on", values: %w[start end center] },
             "data-collapsed" => "set while the region is collapsed",
             "data-resizing" => "set by the controller while a pointer drags it"
           },
           vars: {
             "--astryx-component-resize-handle-pane" => "Set by the controller: the region's size, which the grab zone never exceeds"
           }
      part "astryx-component-resize-handle-zone", "The invisible grab zone centred on the line, 16px across"
      part "astryx-component-resize-handle-pill", "The 3px by 32px grip beside the line; a block given to the helper replaces it"

      # The region's starting size, then the separator with its grab zone
      # and its pill (or the block's content in its place).
      # @api private
      def call
        inner = safe_join([ element_tag(:div, "", **element_attributes(:zone)), content.presence || pill ])
        safe_join([ size_style, element_tag(:div, inner, **root_attributes) ].compact)
      end

      # The separator's role, name, value and state.
      # @api private
      def root_attributes
        super({
          "role" => "separator",
          "tabindex" => "0",
          "aria-label" => label.presence || LABEL,
          "aria-controls" => controls,
          "aria-orientation" => horizontal? ? "vertical" : "horizontal",
          "aria-valuenow" => number(value_now),
          "aria-valuemin" => number(min_px),
          "aria-valuemax" => (number(max_px) if max_px.finite?),
          "aria-valuetext" => (collapsed_text if collapsed?),
          "aria-disabled" => ("true" if disabled),
          "data-direction" => direction_name,
          "data-divider" => ("" if divider),
          "data-always-visible" => ("" if always_visible),
          "data-pill" => side,
          "data-collapsed" => ("" if collapsed?)
        }.compact)
      end

      def direction_name = direction.to_s
      def placement_name = pill_placement.to_s
      def collapsed_text = collapsed_label.presence || COLLAPSED_LABEL
      def collapse_threshold = collapsed_size.to_f
      def collapsed? = collapsible && collapsed
      def saves? = auto_save_id.present?
      def container? = container.present?
      def default_spec = @default_spec ||= spec_for(default_size, DEFAULT_SIZE, "default_size")
      def min_spec = @min_spec ||= spec_for(min_size, DEFAULT_MIN, "min_size")

      # The maximum's spec; an empty one is unbounded.
      def max_spec = @max_spec ||= max_size.nil? ? {} : (parse(max_size) || refuse("max_size", max_size, {}))

      # The snap points: the finite, non-negative numbers given.
      def snap_points = @snap_points ||= Array(snaps).filter_map { |point| Float(point, exception: false) }.select { _1.finite? && _1 >= 0 }.map { number(_1) }

      private

      def horizontal? = direction == :horizontal

      # The pill's side: the region's side under :auto, the other side
      # while the region is collapsed.
      def side
        return placement_name unless pill_placement == :auto

        own = reversed ? "end" : "start"
        return own unless collapsed?

        own == "start" ? "end" : "start"
      end

      def pill = element_tag(:div, "", **element_attributes(:pill))

      # The region's starting size, and its collapsed look until the
      # controller takes the region over, as a rule naming its id.
      def size_style
        unless controls.to_s.match?(ID)
          Rails.logger.warn("astryx_component_resize_handle wrote no starting size for controls: #{controls.inspect[0, 80]} " \
                            "(an id of letters, digits, _ and -, starting with a letter)")
          return
        end

        selector = "##{controls}"
        rules = [ "#{selector} { flex-shrink: 0; #{axis}: #{starting_css}; }" ]
        rules << "#{selector}:not([data-astryx-component-resize-handle-sized]) { #{collapsed_css} }" if collapsed?
        element_tag(:style, rules.join(" ").html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- built from an id held to ID and numbers
      end

      def axis = horizontal? ? "width" : "height"

      def collapsed_css
        edge = horizontal? ? "inline" : "block"
        "#{axis}: 0px; padding-#{edge}: 0; margin-#{edge}: 0; border-#{edge}-width: 0; overflow: clip; visibility: hidden;"
      end

      # The starting size as CSS: pixels when every size is in pixels, else
      # the percentages as CSS lengths the controller replaces once it has
      # measured.
      def starting_css
        specs = [ default_spec, min_spec, max_spec ]
        return "#{number(starting_px)}px" if specs.none? { _1.key?("percent") }

        low = css_length(min_spec)
        start = css_length(default_spec)
        max_spec.empty? ? "max(#{low}, #{start})" : "clamp(#{low}, #{start}, #{css_length(max_spec)})"
      end

      def css_length(spec)
        return "#{number(spec["px"])}px" if spec.key?("px")

        unit = container? ? "%" : (horizontal? ? "vw" : "vh")
        share = "#{number(spec["percent"])}#{unit}"
        return "max(#{share}, #{number(spec["min"])}px)" if spec.key?("min")
        return "min(#{share}, #{number(spec["max"])}px)" if spec.key?("max")

        share
      end

      # The separator's value: the size within the minimum and the maximum,
      # the minimum while collapsed.
      def value_now
        size = collapsed? ? 0 : starting_px
        [ [ size, min_px ].max, max_px ].min
      end

      def starting_px = clamp(to_px(default_spec), min_px, max_px)
      def min_px = @min_px ||= to_px(min_spec)
      def max_px = @max_px ||= max_spec.empty? ? Float::INFINITY : to_px(max_spec)

      # The size within the bounds, on the nearest snap point when there
      # are any; the maximum wins over the minimum.
      def clamp(size, low, high)
        clamped = [ high, [ low, size ].max ].min
        return clamped if snap_points.empty?

        nearest = snap_points.min_by { (clamped - _1).abs }
        [ high, [ low, nearest ].max ].min
      end

      # A spec in pixels: a percentage of the server's basis, then its bound.
      def to_px(spec)
        return spec["px"].to_f if spec.key?("px")

        share = ((spec["percent"].to_f / 100) * SERVER_BASIS).round
        return [ share, spec["min"] ].max if spec.key?("min")
        return [ share, spec["max"] ].min if spec.key?("max")

        share
      end

      def spec_for(value, fallback, name) = parse(value) || refuse(name, value, { "px" => fallback })

      # A size as the controller reads it: { "px" => n } or
      # { "percent" => n } with one "min" or "max" in pixels.
      def parse(value)
        case value
        when Numeric then pixels(value)
        when String, Symbol then parse_string(value.to_s.strip)
        when Hash then parse_percent(value.transform_keys(&:to_s))
        end
      end

      def parse_string(text)
        if (match = PX.match(text)) then { "px" => number(match[1].to_f) }
        elsif (match = PERCENT.match(text)) && match[1].to_f <= 100 then { "percent" => number(match[1].to_f) }
        end
      end

      def parse_percent(hash)
        share = Float(hash["percent"], exception: false)
        return unless share&.between?(0, 100) && hash.size == 2

        bound = (hash.keys - [ "percent" ]).first
        return unless %w[min max].include?(bound)

        px = pixels(hash[bound])
        px && { "percent" => number(share), bound => px["px"] }
      end

      def pixels(value)
        amount = Float(value, exception: false)
        { "px" => number(amount) } if amount&.finite? && amount >= 0
      end

      def refuse(name, value, fallback)
        Rails.logger.warn("astryx_component_resize_handle refused #{name}: #{value.inspect[0, 80]} " \
                          "(pixels, \"Npx\", \"N%\", or { percent:, min: } / { percent:, max: })")
        fallback
      end

      # A whole number as an integer, else the float.
      def number(value)
        float = value.to_f
        float == float.round ? float.round : float.round(3)
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no request or session to keep one in.
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
