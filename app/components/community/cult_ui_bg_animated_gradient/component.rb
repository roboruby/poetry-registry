# frozen_string_literal: true

module Community
  module CultUiBgAnimatedGradient
    # A background that moves through a list of radial gradients and back,
    # over and over. Each gradient is a centre (x and y in percent of the
    # box) and its colour stops (a colour and a position in percent),
    # drawn as radial-gradient(circle at x% y%, colour position%, ...).
    # The background passes through them in order, at a steady pace, in
    # animation_duration seconds, then back again; between two gradients
    # of the same shape the colours and numbers are mixed in place, and a
    # gradient of another shape (more or fewer colours) is taken at once.
    # The gradient fills the component's own box (give it a height with
    # class:) and the block's content sits above it. The server paints
    # the first gradient; a Stimulus controller runs the motion while the
    # box is on screen and the tab is visible, and reduced motion keeps
    # the first gradient, still.
    #
    # Adapted from cult-ui's bg-animated-gradient (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A hero over the original's two blue and teal gradients
    #   <%= cult_ui_bg_animated_gradient(class: "h-svh bg-background") do %>
    #     <h1 class="p-12 text-4xl font-semibold">Welcome</h1>
    #   <% end %>
    # @example Two gradients in theme colours, over ten seconds
    #   <%= cult_ui_bg_animated_gradient(animation_duration: 10, class: "h-[500px] rounded-lg", gradients: [
    #         { center_x: 20, center_y: 80, stops: [{ color: "var(--chart-1)", position: 0 },
    #                                               { color: "transparent", position: 60 }] },
    #         { center_x: 80, center_y: 20, stops: [{ color: "var(--chart-4)", position: 0 },
    #                                               { color: "transparent", position: 60 }] }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_bg_animated_gradient

      # The original demo's gradients: blue, deeper blue and teal round a
      # point low on the left, then teal, deeper blue and blue round a
      # point high on the right, each fading to transparent at 75%.
      DEFAULT_GRADIENTS = [
        { center_x: 30, center_y: 70,
          stops: [ { color: "#3498DB", position: 0 }, { color: "#2980B9", position: 25 },
                   { color: "#1ABC9C", position: 50 }, { color: "transparent", position: 75 } ] },
        { center_x: 70, center_y: 30,
          stops: [ { color: "#16A085", position: 0 }, { color: "#2980B9", position: 25 },
                   { color: "#3498DB", position: 50 }, { color: "transparent", position: 75 } ] }
      ].freeze
      # A colour as CSS writes one: hex, a word, a function such as var(),
      # rgb() or oklch(). Nothing that could close the declaration.
      COLOR = %r{\A[#\w\s().,%+\-/]+\z}
      # The custom property the item's stylesheet paints the layer with.
      IMAGE = "--community-cult-ui-bg-animated-gradient-image"

      AGENT_RULES = [
        "A decorative background that fills its own box: give it a height with class: (h-svh, h-[500px]) and a " \
        "surface under its transparent stops (bg-background), and put the page's content in its block.",
        "gradients: is a list of { center_x:, center_y:, stops: [{ color:, position: }] } in percent; colours take " \
        "any CSS colour, theme tokens such as var(--chart-1) included. Gradients with as many colours mix as the " \
        "background moves between them; a different count switches at once.",
        "With an id:, controls on the page edit it at once (data-cult-ui-bg-animated-gradient-for: the id and " \
        "-option: animation_duration, center_x, center_y, color or position), and buttons with commandfor: the " \
        "id run --add-gradient, --remove-gradient, --add-stop, --remove-stop and --copy."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-bg-animated-gradient" do
            register
            value :gradients, from: :gradients_json
            value :animation_duration
            action :command, on: :command
          end
        end
        on :layer do
          controller(:"community--cult-ui-bg-animated-gradient") { target :layer }
        end
      end

      option :gradients, ActiveModel::Type::Value.new, default: DEFAULT_GRADIENTS,
                                                      doc: "The gradients the background moves through, in order: each " \
                                                           "{ center_x:, center_y:, stops: [{ color:, position: }] }, " \
                                                           "numbers in percent of the box. The original demo's two " \
                                                           "blue and teal gradients by default."
      option :animation_duration, :float, default: 5.0,
                                          doc: "Seconds to pass from the first gradient to the last; the way back " \
                                               "takes as long."

      validate :known_values

      part "cult-ui-bg-animated-gradient", "The positioned box the gradient fills; its height comes from class:"
      part "cult-ui-bg-animated-gradient-layer", "The decorative layer over the whole box, painted with the gradient"
      part "cult-ui-bg-animated-gradient-content", "The content above the gradient"

      def call
        element_tag(:div, **root_attributes) do
          safe_join([
            element_tag(:div, "", **element_attributes(:layer, { "aria-hidden" => "true", "style" => first_style })),
            (element_tag(:div, content, **element_attributes(:content)) if content?)
          ].compact)
        end
      end

      private

      def normalized = @normalized ||= self.class.normalize(gradients)

      def gradients_json = normalized.to_json

      # The first gradient as a custom property, only when it is not the
      # original's (the stylesheet holds that one): what the page shows
      # before the controller paints. Where a strict content security policy
      # drops style attributes, the original's first gradient shows until
      # then. A colour that is not plain CSS (one that could close the
      # declaration) writes nothing.
      def first_style
        return if normalized.first && normalized.first["stops"].any? { !_1["color"].match?(COLOR) }

        first = normalized.first ? self.class.image(normalized.first) : "none"
        "#{IMAGE}: #{first}" unless first == self.class.image(self.class.normalize(DEFAULT_GRADIENTS).first)
      end

      class << self
        # Gradients with string keys and numbers, as the controller reads them
        # (the original's names: stops, centerX, centerY). Keys may be
        # symbols or strings, snake_case or the original's camelCase.
        def normalize(list)
          Array(list).map do |gradient|
            fields = fields_of(gradient)
            stops = Array(fields["stops"]).map do |stop|
              entry = fields_of(stop)
              { "color" => entry["color"].to_s.strip, "position" => number(entry["position"]) }
            end
            { "stops" => stops, "centerX" => number(fields["center_x"]), "centerY" => number(fields["center_y"]) }
          end
        end

        # A normalized gradient as the original writes it.
        def image(gradient)
          stops = gradient["stops"].map { |stop| "#{stop["color"]} #{stop["position"]}%" }
          "radial-gradient(circle at #{gradient["centerX"]}% #{gradient["centerY"]}%, #{stops.join(", ")})"
        end

        def fields_of(value)
          value.is_a?(Hash) ? value.to_h.transform_keys { _1.to_s.underscore } : {}
        end

        # A whole number as an Integer (30, not 30.0), as the original prints it.
        def number(value)
          found = (value.is_a?(Numeric) ? value : Float(value.to_s, exception: false)).to_f
          return 0 unless found.finite?

          found == found.round ? found.round : found
        end
      end

      def numeric?(value) = value.is_a?(Numeric) || !Float(value.to_s, exception: false).nil?

      def known_values
        errors.add(:animation_duration, "must be above 0") unless animation_duration.to_f.positive?
        return errors.add(:gradients, "must be a list") unless gradients.is_a?(Array)

        gradients.each_with_index { |gradient, index| check_gradient(gradient, "gradient #{index + 1}") }
      end

      def check_gradient(gradient, name)
        return errors.add(:gradients, "#{name} must be a Hash") unless gradient.is_a?(Hash)

        fields = self.class.fields_of(gradient)
        %w[center_x center_y].each do |key|
          errors.add(:gradients, "#{name}'s #{key} must be a number") unless numeric?(fields[key])
        end
        return errors.add(:gradients, "#{name}'s stops must be a list") unless fields["stops"].is_a?(Array)

        fields["stops"].each_with_index do |stop, at|
          entry = self.class.fields_of(stop)
          errors.add(:gradients, "#{name}'s stop #{at + 1} is not a CSS colour") unless entry["color"].to_s.strip.match?(COLOR)
          errors.add(:gradients, "#{name}'s stop #{at + 1} position must be a number") unless numeric?(entry["position"])
        end
      end
    end
  end
end
