# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentSyntaxTheme
    # Sets the syntax colours of every code block inside it: a div with
    # display: contents and the theme's name in data-astryx-syntax-theme,
    # and a <style> block scoped to it, with the page's Content Security
    # Policy nonce, that writes the --astryx-component-code-block-* colour
    # properties on each code block within. A theme is a preset's name or a
    # hash of its own, each colour a value or a [light, dark] pair. The
    # code block's look comes from astryx-component-code-block, which reads
    # these properties; a block outside the wrapper keeps its defaults.
    #
    # Adapted from Astryx's SyntaxTheme (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/theme/syntax/ (SyntaxTheme.tsx, defineSyntaxTheme.ts,
    # presets.ts, tokens.ts) at v0.7.22. The original's defineSyntaxTheme()
    # becomes a plain hash, and its useSyntaxTheme() hook, which hands
    # colours to canvas painters, has no server meaning and is left out.
    #
    # @example A preset around a code block
    #   <%= astryx_component_syntax_theme(theme: :dracula) do %>
    #     <%= poetry_code_block(code: "puts 1", language: "ruby") %>
    #   <% end %>
    #
    # @example A theme of its own, one colour a light and dark pair
    #   <%= astryx_component_syntax_theme(theme: { name: "mine", tokens: MY_TOKENS }) do %>
    #     <%= poetry_code_block(code: "puts 1", language: "ruby") %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_syntax_theme

      requires_content "the code blocks the theme colours"

      AGENT_RULES = [
        "theme: is a preset's name (:one_dark_pro, :dracula, :github_light, ...) or { name:, tokens: } with all 14 colour tokens; a colour is one CSS value or a [light, dark] pair.",
        "Put poetry_code_block inside it, under the astryx-component-code-block scope class: the colour properties mean nothing without that restyle.",
        "A preset paints the block's own background and plain text, so a dark preset stays dark on a light page."
      ].freeze

      # The colours every theme sets, and the diff rows' optional slots. The
      # diff header slot has no part in the code block restyle and is
      # accepted, then ignored.
      REQUIRED = %i[keyword string comment number function type variable operator constant tag attribute property punctuation background].freeze
      OPTIONAL = %i[added removed diff_header added_marker removed_marker].freeze

      # Colour values of the twelve presets, as the original's presets.ts
      # takes them from each theme's own VS Code extension. Every source is
      # MIT licensed and only colour values are used:
      #   One Dark Pro (Binaryify), Dracula (Zeno Rocha), Monokai (Wimer
      #   Hazenberg), Nord (Arctic Ice Studio / Sven Greb), Tokyo Night and
      #   Tokyo Night Light (enkia), Catppuccin Mocha and Latte (Catppuccin
      #   contributors), GitHub Light and Dark (GitHub Primer team),
      #   Solarized Light (Ethan Schoonover), One Light (GitHub / Atom team).
      PRESETS = {
        one_dark_pro: { keyword: "#c678dd", string: "#98c379", comment: "#5c6370", number: "#d19a66", function: "#61afef", type: "#e5c07b", variable: "#e06c75", operator: "#56b6c2", constant: "#d19a66", tag: "#e06c75", attribute: "#d19a66", property: "#e06c75", punctuation: "#abb2bf", background: "#282c34" },
        dracula: { keyword: "#ff79c6", string: "#f1fa8c", comment: "#6272a4", number: "#bd93f9", function: "#50fa7b", type: "#8be9fd", variable: "#f8f8f2", operator: "#ff79c6", constant: "#bd93f9", tag: "#ff79c6", attribute: "#50fa7b", property: "#66d9ef", punctuation: "#f8f8f2", background: "#282a36" },
        monokai: { keyword: "#f92672", string: "#e6db74", comment: "#75715e", number: "#ae81ff", function: "#a6e22e", type: "#66d9ef", variable: "#f8f8f2", operator: "#f92672", constant: "#ae81ff", tag: "#f92672", attribute: "#a6e22e", property: "#66d9ef", punctuation: "#f8f8f2", background: "#272822" },
        nord: { keyword: "#81a1c1", string: "#a3be8c", comment: "#616e88", number: "#b48ead", function: "#88c0d0", type: "#8fbcbb", variable: "#d8dee9", operator: "#81a1c1", constant: "#b48ead", tag: "#81a1c1", attribute: "#8fbcbb", property: "#88c0d0", punctuation: "#d8dee9", background: "#2e3440" },
        tokyo_night: { keyword: "#9d7cd8", string: "#9ece6a", comment: "#565f89", number: "#ff9e64", function: "#7aa2f7", type: "#2ac3de", variable: "#c0caf5", operator: "#89ddff", constant: "#ff9e64", tag: "#f7768e", attribute: "#bb9af7", property: "#73daca", punctuation: "#9abdf5", background: "#1a1b26" },
        catppuccin_mocha: { keyword: "#cba6f7", string: "#a6e3a1", comment: "#6c7086", number: "#fab387", function: "#89b4fa", type: "#f9e2af", variable: "#cdd6f4", operator: "#89dceb", constant: "#fab387", tag: "#f38ba8", attribute: "#f9e2af", property: "#94e2d5", punctuation: "#bac2de", background: "#1e1e2e" },
        github_dark: { keyword: "#ff7b72", string: "#a5d6ff", comment: "#8b949e", number: "#79c0ff", function: "#d2a8ff", type: "#ffa657", variable: "#e6edf3", operator: "#ff7b72", constant: "#79c0ff", tag: "#7ee787", attribute: "#79c0ff", property: "#79c0ff", punctuation: "#c9d1d9", background: "#0d1117" },
        github_light: { keyword: "#cf222e", string: "#0a3069", comment: "#6e7781", number: "#0550ae", function: "#8250df", type: "#953800", variable: "#24292f", operator: "#cf222e", constant: "#0550ae", tag: "#116329", attribute: "#0550ae", property: "#0550ae", punctuation: "#24292f", background: "#ffffff" },
        solarized_light: { keyword: "#859900", string: "#2aa198", comment: "#93a1a1", number: "#d33682", function: "#268bd2", type: "#b58900", variable: "#657b83", operator: "#859900", constant: "#cb4b16", tag: "#268bd2", attribute: "#b58900", property: "#268bd2", punctuation: "#586e75", background: "#fdf6e3" },
        one_light: { keyword: "#a626a4", string: "#50a14f", comment: "#a0a1a7", number: "#986801", function: "#4078f2", type: "#c18401", variable: "#e45649", operator: "#0184bc", constant: "#986801", tag: "#e45649", attribute: "#986801", property: "#e45649", punctuation: "#383a42", background: "#fafafa" },
        catppuccin_latte: { keyword: "#8839ef", string: "#40a02b", comment: "#9ca0b0", number: "#fe640b", function: "#1e66f5", type: "#df8e1d", variable: "#4c4f69", operator: "#179299", constant: "#fe640b", tag: "#d20f39", attribute: "#df8e1d", property: "#179299", punctuation: "#6c6f85", background: "#eff1f5" },
        tokyo_night_light: { keyword: "#8c4351", string: "#485e30", comment: "#9699a3", number: "#965027", function: "#34548a", type: "#166775", variable: "#343b58", operator: "#34548a", constant: "#965027", tag: "#8c4351", attribute: "#8f5e15", property: "#33635c", punctuation: "#343b58", background: "#d5d6db" }
      }.each_value(&:freeze).freeze

      # What a value may hold: a colour, or a function of colours. Nothing
      # that could end the declaration or the block (; { } < >), quote,
      # escape, or load anything.
      VALUE = %r{\A[ \w#%.,()+*/-]+\z}
      LOADS = /url\s*\(/i

      PREFIX = "--astryx-component-code-block-"

      option :theme, ActiveModel::Type::Value.new, default: :one_dark_pro,
                                                   doc: "A preset's name, or { name:, tokens: } with the 14 colours (each a value or a [light, dark] pair) and optional added, removed, added_marker, removed_marker."

      part "astryx-component-syntax-theme", "The wrapper, display: contents; the theme's <style> block is its first child",
           states: { "data-astryx-syntax-theme" => "the theme's name",
                     "data-astryx-component-syntax-theme" => "the scope its <style> block is written for" }

      # Enforces the subtree and the theme.
      # @api private
      def before_render
        ensure_content!
        definition
      end

      # The wrapper, the theme's scoped <style> block, then the subtree.
      # @api private
      def call
        element_tag(:div, safe_join([ style_block, content ]), **root_attributes)
      end

      # The root's attributes: the theme's name and the scope its <style> names.
      def root_attributes
        super("data-astryx-syntax-theme" => definition.first, "data-astryx-component-syntax-theme" => scope)
      end

      private

      # [name, { key => value or [light, dark] }] for the theme given.
      def definition
        @definition ||= begin
          given = theme
          if given.respond_to?(:to_h) && !given.is_a?(Symbol) && !given.is_a?(String)
            hash = given.to_h.transform_keys(&:to_sym)
            tokens = (hash[:tokens] || {}).to_h.transform_keys { _1.to_s.tr("-", "_").to_sym }
            missing = REQUIRED - tokens.keys
            raise ArgumentError, "a syntax theme needs #{missing.join(', ')}" unless missing.empty?
            raise ArgumentError, "a syntax theme needs a name" if hash[:name].to_s.strip.empty?

            [ hash[:name].to_s, tokens ]
          else
            preset = given.to_s.tr("-", "_").to_sym
            raise ArgumentError, "unknown syntax preset #{given.inspect}: #{PRESETS.keys.join(', ')}" unless PRESETS.key?(preset)

            [ preset.to_s.tr("_", "-"), PRESETS.fetch(preset) ]
          end
        end
      end

      # The theme's own declarations as the code block's properties,
      # property name to CSS value. A refused value is left out, so that
      # slot keeps the restyle's default.
      def colours
        @colours ||= begin
          written = {}
          (REQUIRED + OPTIONAL).each do |key|
            next unless definition.last.key?(key)
            next unless (values = read(key, definition.last[key]))

            written[key] = values.uniq.size == 1 ? values.first : "light-dark(#{values.join(', ')})"
          end
          written.except(:diff_header).transform_keys { |key| "#{PREFIX}#{key.to_s.tr('_', '-')}" }
        end
      end

      # Declarations for the block, the copy button and the section
      # container's own fill.
      def block_declarations
        mixes = colours.key?("#{PREFIX}punctuation") ? derived : {}
        colours.except("#{PREFIX}background").merge(mixes)
      end

      # What follows from the theme's punctuation colour: the rules and
      # borders, the highlighted line and an unset marker, so a preset reads
      # on its own background whatever the page.
      def derived
        punctuation = "var(#{PREFIX}punctuation)"
        mixes = {
          "--border" => "color-mix(in oklab, #{punctuation} 25%, transparent)",
          "#{PREFIX}highlight" => "color-mix(in oklab, #{punctuation} 20%, transparent)"
        }
        %w[added-marker removed-marker].each do |marker|
          mixes["#{PREFIX}#{marker}"] = punctuation unless colours.key?("#{PREFIX}#{marker}")
        end
        mixes
      end

      # Unlayered, so they beat the restyle's layered values on the block
      # itself and for dark. Every value passed VALUE.
      def style_block
        base = "[data-astryx-component-syntax-theme=\"#{scope}\"] [data-slot=\"code-block\"]"
        rules = [ rule(base, block_declarations) ]
        if (background = colours["#{PREFIX}background"])
          rules << rule("#{base}:not(.astryx-component-code-block-section)", "#{PREFIX}background" => background)
        end
        if colours.key?("#{PREFIX}punctuation")
          rules << rule("#{base} [data-slot=\"code-block-copy-button\"]",
                        "#{PREFIX}hover" => "color-mix(in oklab, var(#{PREFIX}punctuation) 12%, transparent)",
                        "#{PREFIX}pressed" => "color-mix(in oklab, var(#{PREFIX}punctuation) 20%, transparent)")
        end
        element_tag(:style, rules.join("\n").html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- names are fixed, values held to VALUE
      end

      def rule(selector, declarations)
        "#{selector} {\n#{declarations.map { |name, value| "  #{name}: #{value};" }.join("\n")}\n}"
      end

      # Named for what it declares: two wrappers with one theme share one
      # name, and a render names it the same every time.
      def scope = @scope ||= Digest::SHA256.hexdigest(colours.to_a.inspect)[0, 12]

      # A value as [value], a pair as [light, dark]; nil, logged, when refused.
      def read(key, value)
        values = Array(value)
        return refuse(key, value, "one value or a [light, dark] pair") unless values.size.between?(1, 2)
        return refuse(key, value, "only a colour or a function of colours") unless values.all? { safe?(_1) }

        values.map(&:strip)
      end

      def safe?(value)
        value.is_a?(String) && value.match?(VALUE) && value.match?(/\S/) && !value.match?(LOADS) && balanced?(value)
      end

      # An open parenthesis would swallow the declarations after it.
      def balanced?(value)
        depth = 0
        value.each_char do |char|
          depth += { "(" => 1, ")" => -1 }.fetch(char, 0)
          return false if depth.negative?
        end
        depth.zero?
      end

      def refuse(key, value, reason)
        Rails.logger.warn("astryx_component_syntax_theme refused #{key.to_s.inspect} (#{reason}): #{value.inspect[0, 80]}")
        nil
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no session to keep one in.
      def style_nonce
        helpers.content_security_policy_nonce if helpers.respond_to?(:content_security_policy_nonce)
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
