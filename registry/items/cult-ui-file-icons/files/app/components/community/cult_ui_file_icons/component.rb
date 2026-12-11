# frozen_string_literal: true

module Community
  module CultUiFileIcons
    # One icon from a set of 19: brand marks (a logo, X, GitHub, Radix, ARIA,
    # npm, Yarn, pnpm, React, Tailwind, Google, Apple, PayPal, v0), a
    # spinner and the JSON, TypeScript, CSS and Bash file glyphs. Pass
    # name: for a glyph, or language: to get the glyph for a file's
    # language (JSON, CSS, and the JavaScript and TypeScript family; any
    # other language gets Poetry's file icon). Every glyph paints with
    # currentColor and sizes by class. Decorative unless given a label:.
    #
    # Adapted from cult-ui's file-icons (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example One glyph, sized by class
    #   <%= cult_ui_file_icons(name: :github, class: "size-6") %>
    # @example The glyph for a language, with a name for assistive technology
    #   <%= cult_ui_file_icons(language: "tsx", label: "TypeScript") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_file_icons

      AGENT_RULES = [
        "name: takes one of the glyph keys (logo, twitter, github, radix, aria, npm, yarn, pnpm, react, tailwind, google, apple, paypal, spinner, json, ts, css, bash, v0); language: maps a file language to a glyph. Give one of them.",
        "An icon is decorative (aria-hidden) unless label: names it."
      ].freeze

      LANGUAGE_GLYPHS = {
        "json" => :json,
        "css" => :css,
        "js" => :ts,
        "jsx" => :ts,
        "ts" => :ts,
        "tsx" => :ts,
        "typescript" => :ts
      }.freeze

      option :name, :string, doc: "The glyph's key: logo, twitter, github, radix, aria, npm, yarn, pnpm, react, tailwind, google, apple, paypal, spinner, json, ts, css, bash or v0."
      option :language, :string, doc: "A file language (json, css, js, jsx, ts, tsx, typescript) in place of name:; any other language draws the file icon. Sized size-4 unless class: sets a size."
      option :label, :string, doc: "A name for the icon. Without it the icon is decorative and hidden from assistive technology."

      part "cult-ui-file-icons", "The icon's svg"

      private

      def glyph
        @glyph ||= if language.present?
          Glyphs[LANGUAGE_GLYPHS[language.to_s.downcase]]
        else
          Glyphs[name.to_s.downcase.tr("-", "_").to_sym]
        end
      end

      def file_icon? = glyph.nil?

      def default_class = language.present? ? "size-4" : nil

      # A language icon is size-4 unless the caller's class sets a size.
      def sized_class
        classes = root_attributes["class"].to_s
        return classes if default_class.nil? || classes.match?(/(?:\A|\s)(?:size|w|h)-/)

        "#{classes} #{default_class}".strip
      end

      def svg_attributes
        attrs = glyph[:attributes].merge("viewBox" => glyph[:view_box], "xmlns" => "http://www.w3.org/2000/svg")
        attrs.merge!(label.present? ? { "role" => "img", "aria-label" => label } : { "aria-hidden" => "true" })
        root_attributes(attrs).merge("class" => sized_class)
      end

      def file_icon_options
        { name: :file, class: sized_class.presence || "size-4" }.merge(label.present? ? { label: label } : {})
      end
    end
  end
end
