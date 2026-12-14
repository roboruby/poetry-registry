# frozen_string_literal: true

# Writes kibo-ui-code-block's file-name icon map (pattern -> Simple Icons
# path data, filename_icons.rb) from Poetry's vendored Simple Icons
# (gems/poetry-simple_icons/icons/brands.tsv), in the original's order: the
# pilot host does not bundle poetry-simple_icons and an item cannot add a
# gem, so the logos are written into the item. The patterns and icon names
# are the original's filenameIconMap (the code block's index.tsx); an icon
# name Si<Name> is the Simple Icons slug lowercased, with the renamed ones
# mapped by hand below. Poetry is found as the Gemfile finds it
# (POETRY_ROOT, else ../poetry beside the repository); --icons DIR points at
# another copy of the icons folder. Run from the repository root:
#
#   bundle exec ruby script/port_tools/kibo-ui/gen_icons.rb registry/items/kibo-ui-code-block/files/app/components/community/kibo_ui_code_block/filename_icons.rb

ROOT = File.expand_path("../../..", __dir__)
arguments = ARGV.dup
if (at = arguments.index("--icons"))
  ICONS_DIR = arguments[at + 1] || abort("--icons takes a folder")
  arguments.slice!(at, 2)
else
  ICONS_DIR = File.join(ENV.fetch("POETRY_ROOT") { File.expand_path("../poetry", ROOT) }, "gems/poetry-simple_icons/icons")
end

MAP = [
  [ ".env", "SiDotenv" ], [ "*.astro", "SiAstro" ], [ "biome.json", "SiBiome" ], [ ".bowerrc", "SiBower" ],
  [ "bun.lockb", "SiBun" ], [ "*.c", "SiC" ], [ "*.cpp", "SiCplusplus" ], [ ".circleci/config.yml", "SiCircleci" ],
  [ "*.coffee", "SiCoffeescript" ], [ "*.module.css", "SiCssmodules" ], [ "*.css", "SiCss3" ], [ "*.dart", "SiDart" ],
  [ "Dockerfile", "SiDocker" ], [ "docusaurus.config.js", "SiDocusaurus" ], [ ".editorconfig", "SiEditorconfig" ],
  [ ".eslintrc", "SiEslint" ], [ "eslint.config.*", "SiEslint" ], [ "gatsby-config.*", "SiGatsby" ],
  [ ".gitignore", "SiGitignoredotio" ], [ "*.go", "SiGo" ], [ "*.graphql", "SiGraphql" ], [ "*.sh", "SiGnubash" ],
  [ "Gruntfile.*", "SiGrunt" ], [ "gulpfile.*", "SiGulp" ], [ "*.hbs", "SiHandlebarsdotjs" ], [ "*.html", "SiHtml5" ],
  [ "*.js", "SiJavascript" ], [ "*.json", "SiJson" ], [ "*.test.js", "SiJest" ], [ "*.less", "SiLess" ],
  [ "*.md", "SiMarkdown" ], [ "*.mdx", "SiMdx" ], [ "mintlify.json", "SiMintlify" ], [ "mocha.opts", "SiMocha" ],
  [ "*.mustache", "SiHandlebarsdotjs" ], [ "*.sql", "SiMysql" ], [ "next.config.*", "SiNextdotjs" ], [ "*.pl", "SiPerl" ],
  [ "*.php", "SiPhp" ], [ "postcss.config.*", "SiPostcss" ], [ "prettier.config.*", "SiPrettier" ],
  [ "*.prisma", "SiPrisma" ], [ "*.pug", "SiPug" ], [ "*.py", "SiPython" ], [ "*.r", "SiR" ], [ "*.rb", "SiRuby" ],
  [ "*.jsx", "SiReact" ], [ "*.tsx", "SiReact" ], [ "readme.md", "SiReadme" ], [ "*.rdb", "SiRedis" ],
  [ "remix.config.*", "SiRemix" ], [ "*.riv", "SiRive" ], [ "rollup.config.*", "SiRollupdotjs" ],
  [ "sanity.config.*", "SiSanity" ], [ "*.sass", "SiSass" ], [ "*.scss", "SiSass" ], [ "*.sc", "SiScala" ],
  [ "*.scala", "SiScala" ], [ "sentry.client.config.*", "SiSentry" ], [ "components.json", "SiShadcnui" ],
  [ "storybook.config.*", "SiStorybook" ], [ "stylelint.config.*", "SiStylelint" ],
  [ ".sublime-settings", "SiSublimetext" ], [ "*.svelte", "SiSvelte" ], [ "*.svg", "SiSvg" ], [ "*.swift", "SiSwift" ],
  [ "tailwind.config.*", "SiTailwindcss" ], [ "*.toml", "SiToml" ], [ "*.ts", "SiTypescript" ],
  [ "vercel.json", "SiVercel" ], [ "vite.config.*", "SiVite" ], [ "*.vue", "SiVuedotjs" ], [ "*.wasm", "SiWebassembly" ]
].freeze

# Icon names whose Simple Icons slug changed since.
RENAMED = { "SiCss3" => "css" }.freeze

out = arguments.fetch(0) { abort "usage: gen_icons.rb [--icons DIR] OUT.rb" }
paths = File.readlines(File.join(ICONS_DIR, "brands.tsv"), chomp: true).to_h { |line| line.split("\t", 2) }
commit = File.read(File.join(ICONS_DIR, "VENDORED_COMMIT")).strip

rows = []
missing = []
MAP.each do |pattern, name|
  slug = RENAMED.fetch(name) { name.delete_prefix("Si").downcase }
  markup = paths[slug]
  if markup.nil?
    missing << "#{pattern} #{name} (#{slug})"
    next
  end
  d = markup[/\A<path d="([^"]*)"\/>\z/, 1] or abort "#{slug}: not one path"
  rows << [ pattern, slug, d ]
end

warn "missing: #{missing.join(", ")}" if missing.any?
warn "#{rows.size} of #{MAP.size} patterns, #{rows.map { _1[1] }.uniq.size} icons, commit #{commit[0, 8]}"

body = rows.map { |pattern, slug, d| "        [ #{pattern.inspect}, #{slug.inspect},\n          #{d.inspect} ]" }.join(",\n")

File.write(out, <<~RUBY)
  # frozen_string_literal: true

  module Community
    module KiboUiCodeBlock
      # The icon beside a file's name in the code block's header: the first
      # pattern the name matches (a * stands for any run of characters, the
      # match is case-sensitive, in the original's order) gives a brand logo
      # drawn on a 24 unit square in the text colour. Generated from Simple
      # Icons (CC0 1.0, https://github.com/simple-icons/simple-icons, commit
      # #{commit[0, 8]}); the logos remain their owners' marks.
      #
      # Adapted from Kibo UI's code-block (MIT, Copyright (c) 2023 Present
      # shadcnblocks), https://github.com/shadcnblocks/kibo: its
      # filenameIconMap, the same patterns in the same order.
      module FilenameIcons
        # [pattern, Simple Icons slug, path data], in match order.
        ALL = [
  #{body}
        ].freeze

        # Each pattern as an anchored expression, beside its path data.
        MATCHERS = ALL.map do |pattern, _slug, path|
          [ Regexp.new("\\\\A\#{Regexp.escape(pattern).gsub("\\\\*", ".*")}\\\\z"), path ]
        end.freeze

        # The path data of the first pattern the file name matches, or nil.
        #
        # @param filename [String]
        # @return [String, nil]
        def self.path_for(filename)
          name = filename.to_s
          MATCHERS.find { |matcher, _path| matcher.match?(name) }&.last
        end
      end
    end
  end
RUBY
