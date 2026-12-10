# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentTheme
    # Applies a theme to the subtree it wraps: a div with display: contents,
    # so its children lay out in its parent, that sets Poetry's tokens for
    # everything inside it and paints its text in the theme's foreground.
    # The tokens are keyed by the original's names, each a value or a
    # [light, dark] pair, and written as Poetry's tokens in a <style> block
    # scoped to the wrapper, with the page's Content Security Policy nonce.
    # Poetry's components inside read the theme's colours and radius; the
    # theme stops at the wrapper, and a theme nested inside another
    # overrides it for its own subtree.
    #
    # Adapted from Astryx's Theme (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/theme/Theme.tsx
    # at v0.7.22. The original's defineTheme() becomes a plain hash of tokens.
    #
    # @example A brand's colours on one region
    #   <%= astryx_component_theme(tokens: { "--color-accent" => ["#D97706", "#FBBF24"], "--radius-container" => "20px" }) do %>
    #     <%= poetry_card { ... } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_theme

      requires_content "the subtree the theme applies to"

      AGENT_RULES = [
        "tokens: is keyed by the original's token names (\"--color-accent\"); a value is one CSS value or a [light, dark] pair of colours.",
        "Compose Poetry's components inside: they read the theme's tokens. Keep a theme as a frozen hash constant and pass it wherever it applies.",
        "mode: :dark makes the subtree dark whatever the page is; :system (the default) follows the page."
      ].freeze

      # Each of the original's tokens the theme names, and the Poetry tokens
      # it writes. Written in this order, so where two write one token the
      # later wins: the text over the icon, the surface over the body.
      FOREGROUND = %w[--foreground --card-foreground --popover-foreground --secondary-foreground].freeze
      TOKEN_MAP = {
        "--color-icon-primary" => FOREGROUND,
        "--color-icon-secondary" => %w[--muted-foreground],
        "--color-text-primary" => FOREGROUND,
        "--color-text-secondary" => %w[--muted-foreground],
        "--color-background-body" => %w[--background],
        "--color-background-surface" => %w[--background],
        "--color-background-card" => %w[--card],
        "--color-background-popover" => %w[--popover],
        "--color-background-muted" => %w[--muted],
        "--color-accent" => %w[--primary --ring],
        "--color-on-accent" => %w[--primary-foreground],
        "--color-neutral" => %w[--secondary],
        "--color-border" => %w[--border],
        "--color-border-control" => %w[--input],
        "--color-error" => %w[--destructive],
        "--color-success" => %w[--success],
        "--color-warning" => %w[--warning],
        "--color-info" => %w[--info]
      }.freeze

      # The original's radii as the step of Poetry's scale each one is
      # (rounded-sm, -md, -xl are --radius times 0.6, 0.8, 1.4): a theme sets
      # the one --radius so that its step is the radius given. The container
      # is written last and wins.
      RADIUS_STEPS = { "--radius-inner" => 0.6, "--radius-element" => 0.8, "--radius-container" => 1.4 }.freeze

      # Poetry's text in a status colour reads a darker companion in light
      # mode (0.85 of its lightness) and the colour itself in dark.
      STRONG = { "--success" => "--success-strong", "--warning" => "--warning-strong", "--info" => "--info-strong" }.freeze

      # A token's name, and what a value may hold: a colour, a length, or a
      # function of them (var, calc, oklch, light-dark). Nothing that could
      # end the declaration or the block (; { } < >), quote, escape, or
      # load anything.
      NAME = /\A--[A-Za-z0-9_-]+\z/
      VALUE = %r{\A[ \w#%.,()+*/-]+\z}
      LOADS = /url\s*\(/i

      option :tokens, ActiveModel::Type::Value.new, default: {},
                                                    doc: "The theme: the original's token names to a value or a [light, dark] pair."
      style :mode, default: :system, variants: %i[system light dark],
                   doc: "system follows the page; dark makes the subtree dark; light gives it a light color-scheme."

      part "astryx-component-theme", "The wrapper, display: contents; the theme's <style> block is its first child",
           states: { "data-astryx-component-theme" => "set when the theme writes a token: the name its <style> block is scoped to" }

      # Enforces the subtree.
      # @api private
      def before_render
        ensure_content!
      end

      # The wrapper, the theme's scoped <style> block, then the subtree.
      # @api private
      def call
        element_tag(:div, safe_join([ style_block, content ]), **root_attributes)
      end

      # The root's attributes: the scope its <style> block names.
      def root_attributes
        declarations.empty? ? super : super("data-astryx-component-theme" => scope)
      end

      private

      # The <style> block. Its names passed NAME and its values VALUE, so
      # nothing in it can close the element or the rule.
      def style_block
        return if declarations.empty?

        rules = declarations.map { |name, value| "  #{name}: #{value};" }.join("\n")
        sheet = "[data-astryx-component-theme=\"#{scope}\"] {\n#{rules}\n}"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- names and values held to NAME and VALUE
      end

      # Named for what it declares, as the original names a theme's CSS for
      # the theme: two wrappers with one theme share one name, and a render
      # names it the same every time.
      def scope = @scope ||= Digest::SHA256.hexdigest(declarations.to_a.inspect)[0, 12]

      # Poetry's tokens, name to value, from the theme's.
      def declarations
        @declarations ||= begin
          given = (tokens || {}).to_h.transform_keys(&:to_s)
          written = {}
          TOKEN_MAP.each do |key, targets|
            next unless given.key?(key) && (values = read(key, given[key]))

            targets.each { |target| written[target] = light_dark(*values) }
            strong = STRONG[targets.first]
            written[strong] = light_dark("oklch(from #{values.first} calc(l * 0.85) c h)", values.last) if strong
          end
          RADIUS_STEPS.each do |key, step|
            next unless given.key?(key) && (values = read(key, given[key]))
            next refuse(key, given[key], "a radius takes one value") if values.size > 1

            written["--radius"] = "calc(#{values.first} / #{step})"
          end
          (given.keys - TOKEN_MAP.keys - RADIUS_STEPS.keys).each do |key|
            next refuse(key, given[key], "not a custom property name") unless key.match?(NAME)
            next unless (values = read(key, given[key]))

            written[key] = light_dark(*values)
          end
          written
        end
      end

      # A value as [value], a pair as [light, dark]; nil, logged, when refused.
      def read(key, value)
        values = Array(value)
        return refuse(key, value, "one value or a [light, dark] pair") unless values.size.between?(1, 2)
        return refuse(key, value, "only a colour, a length or a function of them") unless values.all? { safe?(_1) }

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

      def light_dark(light, dark = light) = light == dark ? light : "light-dark(#{light}, #{dark})"

      def refuse(key, value, reason)
        Rails.logger.warn("astryx_component_theme refused #{key.to_s.inspect} (#{reason}): #{value.inspect[0, 80]}")
        nil
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no session to keep one in (a broadcast rendered in a job).
      def style_nonce
        helpers.content_security_policy_nonce if helpers.respond_to?(:content_security_policy_nonce)
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
