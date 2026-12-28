# frozen_string_literal: true

# Whether an item's motion follows the page. An app says what its page does
# with data-motion on <html>: "reduce" stills it whatever the system asks,
# "full" lets it move though the system asks for less, and with neither the
# system's own setting decides. Poetry's parts read it in that order, so an
# item that asks the system alone moves on a page that is still, or is
# still on a page that moves.
#
# An item can ask in three places, and each has its way of asking right:
#
#   css      a @media (prefers-reduced-motion) block leaves out the page
#            that says otherwise, and the same rules stand once more for the
#            page that says so:
#
#              @media (prefers-reduced-motion: reduce) {
#                :where(:root:not([data-motion="full"])) { ... }
#              }
#              :where(:root[data-motion="reduce"]) { ... }
#
#   classes  motion-off: and motion-on:, never Tailwind's motion-reduce:
#            and motion-safe:, which read the system's setting alone
#   scripts  prefersReducedMotion() (@poetry/motion/policy, or
#            @poetry/controllers/helpers/motion), or data-motion read beside
#            the system's setting
module MotionRules
  QUERY = /prefers-reduced-motion/
  # What each query asks the system for: what the page says against it, and
  # what the page says for it.
  PAGE = { "reduce" => %w[full reduce], "no-preference" => %w[reduce full] }.freeze
  CLASSES = { "motion-reduce:" => "motion-off:", "motion-safe:" => "motion-on:" }.freeze
  CLASS = /(?<![\w-])(?:#{CLASSES.keys.map { Regexp.escape(_1) }.join("|")})(?=[\w\[(!*@-])/
  SCRIPT = /\.(?:js|mjs|jsx|ts|tsx)\z/

  module_function

  # What is wrong with an item's motion rules. css: its stylesheet. files:
  # the text of each of its files, by the name to call it.
  def problems(css:, files:)
    in_css(css.to_s) + files.flat_map { |name, text| in_file(name, text.to_s) }
  end

  def in_css(css)
    css = css.gsub(%r{/\*.*?\*/}m, " ")
    blocks(css).flat_map do |query, body, rest|
      asked = query[/prefers-reduced-motion\s*:\s*([\w-]+)/, 1]
      # Written as "not", or with no value (which means reduce), a query says the opposite of what it names.
      next [ "its stylesheet asks #{query.inspect}; ask for reduce or for no-preference" ] if query.match?(/\bnot\b/) || !PAGE.key?(asked)

      against, with = PAGE.fetch(asked)
      left_out = body.match?(/:not\(\s*\[data-motion=["']?#{against}["']?\]\s*\)/)
      again = rest.match?(/(?<!:not\()\[data-motion=["']?#{with}["']?\]/)
      next [] if left_out && again

      [ "its stylesheet's #{query} follows the system's setting and not the page's: " \
        "#{[ (%(leave out :root:not([data-motion="#{against}"]) inside it) unless left_out),
             (%(give the same rules to :root[data-motion="#{with}"] beside it) unless again) ].compact.join(", and ")}" ]
    end.uniq
  end

  def in_file(name, text)
    found = text.scan(CLASS).uniq.map do |prefix|
      "#{name}: #{prefix} follows the system's setting and not the page's; use #{CLASSES.fetch(prefix)}"
    end
    return found unless name.match?(SCRIPT)

    code = text.gsub(%r{/\*.*?\*/}m, " ").gsub(%r{(?<![:"'`\\])//.*$}, "")
    return found if !code.match?(QUERY) || code.match?(/prefersReducedMotion\b(?!\s*=)|data-motion|dataset\??\.motion\b/)

    found << "#{name}: it asks the system for reduced motion and never reads the page's data-motion; use prefersReducedMotion()"
  end

  # Every @media block that asks: its query, what it holds, and the
  # stylesheet without it.
  def blocks(css)
    found = []
    from = 0
    while (asks = css.match(/@media\b([^{};]*prefers-reduced-motion[^{};]*)\{/, from))
      stop = closing(css, asks.end(0))
      found << [ "@media #{asks[1].strip}", css[asks.end(0)...stop], css[0...asks.begin(0)] + css[stop..].to_s ]
      from = asks.end(0)
    end
    found
  end

  def closing(css, from)
    depth = 1
    from += 1 while from < css.size && (depth += { "{" => 1, "}" => -1 }.fetch(css[from], 0)).positive?
    from
  end
end
