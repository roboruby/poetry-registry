# frozen_string_literal: true

module Community
  module ReuiFileType
    # What the file type icon knows: its families, colours, extensions,
    # MIME types and well-known names, and the two resolvers a host calls on
    # the server, get_file_type (a file name, path, URL, bare extension or
    # MIME type to a type) and get_file_type_category (a type to its
    # family). The tables are the original's.
    #
    # Adapted from ReUI's file type (MIT, Copyright (c) 2025 Keenthemes Inc),
    # https://github.com/keenthemes/reui.
    module Types
      # The families a type belongs to. A family picks the glyph and the
      # default colour; :file is the family of an unknown extension.
      CATEGORIES = %i[
        archive audio code design document empty executable file folder font image presentation spreadsheet video
      ].freeze

      # The families that can be passed as a type on their own, glyph only.
      FAMILIES = (CATEGORIES - %i[file]).freeze

      # The type's colour class on the icon's root, each written whole so the
      # stylesheet build generates it. :neutral takes a lighter page fill and
      # a darker glyph in the solid variant, :yellow takes dark label text
      # (white on it stays under 3:1), and :mono is the theme's muted grey
      # with the label text in the page colour.
      TONES = {
        neutral: "text-zinc-500 [--file-type-fill:color-mix(in_oklab,currentColor_45%,white)] " \
                 "[--file-type-glyph:color-mix(in_oklab,currentColor_80%,black)]",
        yellow: "text-yellow-500 [--file-type-foreground:var(--color-yellow-950)]",
        amber: "text-amber-600",
        blue: "text-blue-600",
        cyan: "text-cyan-600",
        emerald: "text-emerald-600",
        fuchsia: "text-fuchsia-600",
        green: "text-green-600",
        indigo: "text-indigo-600",
        orange: "text-orange-600",
        pink: "text-pink-600",
        purple: "text-purple-600",
        red: "text-red-600",
        rose: "text-rose-600",
        sky: "text-sky-600",
        teal: "text-teal-600",
        violet: "text-violet-600",
        mono: "text-muted-foreground [--file-type-foreground:var(--background)]"
      }.freeze

      # The family colours, which a format without a colour of its own takes.
      CATEGORY_TONES = {
        archive: :neutral, audio: :pink, code: :blue, design: :purple, document: :blue, empty: :neutral,
        executable: :neutral, file: :neutral, folder: :violet, font: :neutral, image: :violet,
        presentation: :red, spreadsheet: :green, video: :blue
      }.freeze

      # A family's accessible name.
      CATEGORY_NAMES = {
        archive: "Archive", audio: "Audio file", code: "Code file", design: "Design file", document: "Document",
        empty: "File", executable: "Application", file: "File", folder: "Folder", font: "Font file",
        image: "Image", presentation: "Presentation", spreadsheet: "Spreadsheet", video: "Video"
      }.freeze

      # Known extensions: a format takes its brand's colour (Word blue, Excel
      # green, the language colours for code), else its family's, and a
      # format with neither (archives, plain text, data, config, fonts,
      # installers) is neutral. A label: shortens a key too long for the
      # band (DOCK for Dockerfile).
      EXTENSIONS = {
        # Documents
        "pdf" => { category: :document, tone: :orange },
        "doc" => { category: :document, tone: :blue },
        "docx" => { category: :document, tone: :blue },
        "odt" => { category: :document, tone: :blue },
        "rtf" => { category: :document, tone: :blue },
        "pages" => { category: :document, tone: :amber },
        "txt" => { category: :document, tone: :neutral },
        "md" => { category: :document, tone: :neutral },
        "log" => { category: :document, tone: :neutral },
        "mdx" => { category: :document, tone: :yellow },
        "mdc" => { category: :document, tone: :neutral },
        "eml" => { category: :document, tone: :neutral },
        "srt" => { category: :document, tone: :neutral },
        "vtt" => { category: :document, tone: :neutral },
        # Spreadsheets
        "xls" => { category: :spreadsheet, tone: :green },
        "xlsx" => { category: :spreadsheet, tone: :green },
        "xlsm" => { category: :spreadsheet, tone: :green },
        "ods" => { category: :spreadsheet, tone: :green },
        "csv" => { category: :spreadsheet, tone: :green },
        "tsv" => { category: :spreadsheet, tone: :green },
        "numbers" => { category: :spreadsheet, tone: :green, label: "NUM" },
        "parquet" => { category: :spreadsheet, tone: :neutral, label: "PARQ" },
        "sqlite" => { category: :spreadsheet, tone: :sky },
        "db" => { category: :spreadsheet, tone: :neutral },
        # Presentations
        "ppt" => { category: :presentation, tone: :red },
        "pptx" => { category: :presentation, tone: :red },
        "odp" => { category: :presentation, tone: :red },
        "key" => { category: :presentation, tone: :blue },
        # Images
        "png" => { category: :image, tone: :yellow },
        "jpg" => { category: :image, tone: :violet },
        "jpeg" => { category: :image, tone: :violet },
        "gif" => { category: :image, tone: :violet },
        "webp" => { category: :image, tone: :violet },
        "avif" => { category: :image, tone: :violet },
        "heic" => { category: :image, tone: :violet },
        "bmp" => { category: :image, tone: :violet },
        "tif" => { category: :image, tone: :violet },
        "tiff" => { category: :image, tone: :violet },
        "ico" => { category: :image, tone: :violet },
        "raw" => { category: :image, tone: :neutral },
        "svg" => { category: :image, tone: :yellow },
        "jxl" => { category: :image, tone: :violet },
        # Video
        "mp4" => { category: :video, tone: :blue },
        "mov" => { category: :video, tone: :blue },
        "avi" => { category: :video, tone: :blue },
        "mkv" => { category: :video, tone: :blue },
        "webm" => { category: :video, tone: :blue },
        "mpeg" => { category: :video, tone: :blue },
        "mpg" => { category: :video, tone: :blue },
        "wmv" => { category: :video, tone: :blue },
        "m3u8" => { category: :video, tone: :blue },
        # Audio
        "mp3" => { category: :audio, tone: :pink },
        "wav" => { category: :audio, tone: :pink },
        "aac" => { category: :audio, tone: :pink },
        "flac" => { category: :audio, tone: :pink },
        "ogg" => { category: :audio, tone: :pink },
        "m4a" => { category: :audio, tone: :pink },
        "aiff" => { category: :audio, tone: :pink },
        "opus" => { category: :audio, tone: :pink },
        # Code and data
        "js" => { category: :code, tone: :yellow },
        "jsx" => { category: :code, tone: :yellow },
        "mjs" => { category: :code, tone: :yellow },
        "ts" => { category: :code, tone: :blue },
        "tsx" => { category: :code, tone: :blue },
        "html" => { category: :code, tone: :orange },
        "htm" => { category: :code, tone: :orange },
        "css" => { category: :code, tone: :purple },
        "scss" => { category: :code, tone: :pink },
        "json" => { category: :code, tone: :neutral },
        "xml" => { category: :code, tone: :neutral },
        "yaml" => { category: :code, tone: :neutral },
        "yml" => { category: :code, tone: :neutral },
        "sql" => { category: :code, tone: :neutral },
        "py" => { category: :code, tone: :blue },
        "java" => { category: :code, tone: :orange },
        "php" => { category: :code, tone: :indigo },
        "rb" => { category: :code, tone: :red },
        "go" => { category: :code, tone: :cyan },
        "rs" => { category: :code, tone: :orange },
        "c" => { category: :code, tone: :neutral },
        "cpp" => { category: :code, tone: :blue },
        "h" => { category: :code, tone: :neutral },
        "cs" => { category: :code, tone: :purple },
        "sh" => { category: :code, tone: :green },
        "rss" => { category: :code, tone: :orange },
        "cjs" => { category: :code, tone: :yellow },
        "mts" => { category: :code, tone: :blue },
        "vue" => { category: :code, tone: :emerald },
        "svelte" => { category: :code, tone: :orange },
        "astro" => { category: :code, tone: :orange },
        "graphql" => { category: :code, tone: :pink, label: "GQL" },
        "gql" => { category: :code, tone: :pink },
        "prisma" => { category: :code, tone: :sky },
        "wasm" => { category: :code, tone: :indigo },
        "map" => { category: :code, tone: :neutral },
        "kt" => { category: :code, tone: :violet },
        "kts" => { category: :code, tone: :violet },
        "swift" => { category: :code, tone: :red },
        "dart" => { category: :code, tone: :teal },
        "lua" => { category: :code, tone: :blue },
        "r" => { category: :code, tone: :sky },
        "scala" => { category: :code, tone: :rose },
        "ex" => { category: :code, tone: :purple },
        "exs" => { category: :code, tone: :purple },
        "hpp" => { category: :code, tone: :blue },
        "cc" => { category: :code, tone: :blue },
        "cu" => { category: :code, tone: :green },
        "ps1" => { category: :code, tone: :blue },
        "bat" => { category: :code, tone: :green },
        "bash" => { category: :code, tone: :green },
        "zsh" => { category: :code, tone: :green },
        "gradle" => { category: :code, tone: :cyan },
        "ipynb" => { category: :code, tone: :orange },
        # Config and infrastructure
        "env" => { category: :code, tone: :neutral },
        "toml" => { category: :code, tone: :neutral },
        "ini" => { category: :code, tone: :neutral },
        "conf" => { category: :code, tone: :neutral },
        "jsonc" => { category: :code, tone: :neutral },
        "lock" => { category: :code, tone: :neutral },
        "git" => { category: :code, tone: :red },
        "ignore" => { category: :code, tone: :neutral },
        "dockerfile" => { category: :code, tone: :blue, label: "DOCK" },
        "makefile" => { category: :code, tone: :green, label: "MAKE" },
        "tf" => { category: :code, tone: :purple },
        "tfvars" => { category: :code, tone: :purple },
        "hcl" => { category: :code, tone: :purple },
        "proto" => { category: :code, tone: :blue },
        "jsonl" => { category: :code, tone: :neutral },
        "ndjson" => { category: :code, tone: :neutral },
        "diff" => { category: :code, tone: :neutral },
        "patch" => { category: :code, tone: :neutral },
        "pem" => { category: :code, tone: :neutral },
        "crt" => { category: :code, tone: :neutral },
        # Archives
        "zip" => { category: :archive, tone: :neutral },
        "rar" => { category: :archive, tone: :neutral },
        "7z" => { category: :archive, tone: :neutral },
        "tar" => { category: :archive, tone: :neutral },
        "gz" => { category: :archive, tone: :neutral },
        "tgz" => { category: :archive, tone: :neutral },
        "bz2" => { category: :archive, tone: :neutral },
        "xz" => { category: :archive, tone: :neutral },
        "zst" => { category: :archive, tone: :neutral },
        "jar" => { category: :archive, tone: :orange },
        "whl" => { category: :archive, tone: :blue },
        # Model weights, packed like an archive
        "safetensors" => { category: :archive, tone: :neutral, label: "SAFE" },
        "gguf" => { category: :archive, tone: :neutral },
        "onnx" => { category: :archive, tone: :neutral },
        "pt" => { category: :archive, tone: :red },
        # Design
        "fig" => { category: :design, tone: :purple },
        "sketch" => { category: :design, tone: :amber },
        "psd" => { category: :design, tone: :sky },
        "ai" => { category: :design, tone: :orange },
        "eps" => { category: :design, tone: :purple },
        "indd" => { category: :design, tone: :pink },
        "aep" => { category: :design, tone: :violet },
        "xd" => { category: :design, tone: :fuchsia },
        # Applications
        "exe" => { category: :executable, tone: :neutral },
        "msi" => { category: :executable, tone: :neutral },
        "dmg" => { category: :executable, tone: :neutral },
        "apk" => { category: :executable, tone: :green },
        "deb" => { category: :executable, tone: :rose },
        "iso" => { category: :executable, tone: :neutral },
        "app" => { category: :executable, tone: :neutral },
        "pkg" => { category: :executable, tone: :neutral },
        "ipa" => { category: :executable, tone: :neutral },
        "aab" => { category: :executable, tone: :green },
        "rpm" => { category: :executable, tone: :red },
        # Fonts
        "ttf" => { category: :font, tone: :neutral },
        "otf" => { category: :font, tone: :neutral },
        "woff" => { category: :font, tone: :neutral },
        "woff2" => { category: :font, tone: :neutral }
      }.freeze

      # The type of a MIME type whose subtype does not name the extension.
      # Anything else under image/, video/, audio/ or font/ falls back to its
      # family.
      MIME_TYPES = {
        "application/pdf" => "pdf",
        "application/msword" => "doc",
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document" => "docx",
        "application/vnd.oasis.opendocument.text" => "odt",
        "application/rtf" => "rtf",
        "application/vnd.ms-excel" => "xls",
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" => "xlsx",
        "application/vnd.oasis.opendocument.spreadsheet" => "ods",
        "application/vnd.ms-powerpoint" => "ppt",
        "application/vnd.openxmlformats-officedocument.presentationml.presentation" => "pptx",
        "application/vnd.oasis.opendocument.presentation" => "odp",
        "application/vnd.ms-excel.sheet.macroenabled.12" => "xlsm",
        "application/vnd.apple.keynote" => "key",
        "application/zip" => "zip",
        "application/x-zip-compressed" => "zip",
        "application/vnd.rar" => "rar",
        "application/x-rar-compressed" => "rar",
        "application/x-7z-compressed" => "7z",
        "application/x-tar" => "tar",
        "application/gzip" => "gz",
        "application/x-gzip" => "gz",
        "application/x-bzip2" => "bz2",
        "application/json" => "json",
        "application/xml" => "xml",
        "application/yaml" => "yaml",
        "application/x-yaml" => "yaml",
        "application/rss+xml" => "rss",
        "application/javascript" => "js",
        "application/x-httpd-php" => "php",
        "application/x-sh" => "sh",
        "application/x-msdownload" => "exe",
        "application/x-msi" => "msi",
        "application/vnd.android.package-archive" => "apk",
        "application/vnd.debian.binary-package" => "deb",
        "application/x-apple-diskimage" => "dmg",
        "application/x-iso9660-image" => "iso",
        "application/x-font-ttf" => "ttf",
        "application/font-woff" => "woff",
        "application/postscript" => "eps",
        "application/vnd.adobe.photoshop" => "psd",
        "image/vnd.adobe.photoshop" => "psd",
        "image/jpeg" => "jpg",
        "image/svg+xml" => "svg",
        "image/x-icon" => "ico",
        "image/vnd.microsoft.icon" => "ico",
        "video/quicktime" => "mov",
        "video/x-msvideo" => "avi",
        "video/x-matroska" => "mkv",
        "audio/mpeg" => "mp3",
        "audio/wav" => "wav",
        "audio/x-wav" => "wav",
        "audio/mp4" => "m4a",
        "audio/x-m4a" => "m4a",
        "audio/x-flac" => "flac",
        "audio/x-aiff" => "aiff",
        "video/x-ms-wmv" => "wmv",
        "text/plain" => "txt",
        "text/markdown" => "md",
        "text/x-markdown" => "md",
        "text/x-python" => "py",
        "text/x-c" => "c",
        "text/yaml" => "yaml",
        "text/csv" => "csv",
        "text/tab-separated-values" => "tsv",
        "text/html" => "html",
        "text/css" => "css",
        "text/javascript" => "js",
        "text/xml" => "xml",
        "application/node" => "cjs",
        "application/java-archive" => "jar",
        "application/x-ipynb+json" => "ipynb",
        "application/x-ndjson" => "ndjson",
        "application/vnd.sqlite3" => "sqlite",
        "application/x-sqlite3" => "sqlite",
        "application/vnd.apple.mpegurl" => "m3u8",
        "application/x-mpegurl" => "m3u8",
        "application/x-subrip" => "srt",
        "message/rfc822" => "eml",
        "application/x-rpm" => "rpm",
        "application/x-pem-file" => "pem",
        "application/x-x509-ca-cert" => "crt",
        "application/pkix-cert" => "crt",
        "application/zstd" => "zst",
        "application/x-xz" => "xz",
        "text/x-c++src" => "cpp",
        "text/x-c++hdr" => "hpp",
        "text/x-kotlin" => "kt",
        "text/x-swift" => "swift",
        "text/x-rsrc" => "r",
        "text/x-lua" => "lua",
        "text/x-scala" => "scala",
        "text/x-diff" => "diff",
        "text/x-patch" => "patch",
        "text/x-makefile" => "makefile"
      }.freeze

      MIME_FAMILIES = { "image" => "image", "video" => "video", "audio" => "audio", "font" => "font", "text" => "txt" }.freeze

      # Names that carry their type with no extension of their own, or with
      # one that names something else ("go.mod" is not a tracker module).
      FILE_NAMES = {
        "containerfile" => "dockerfile",
        "gnumakefile" => "makefile",
        ".dev.vars" => "env",
        ".gitignore" => "git",
        ".gitattributes" => "git",
        ".gitmodules" => "git",
        ".gitkeep" => "git",
        ".gitconfig" => "git",
        ".git-blame-ignore-revs" => "git",
        ".mailmap" => "git",
        "bun.lockb" => "lock",
        "go.sum" => "lock",
        "go.mod" => "go",
        "go.work" => "go",
        "gemfile" => "rb",
        "rakefile" => "rb",
        "brewfile" => "rb",
        "podfile" => "rb",
        "vagrantfile" => "rb",
        "fastfile" => "rb",
        ".bashrc" => "bash",
        ".bash_profile" => "bash",
        ".bash_aliases" => "bash",
        ".bash_logout" => "bash",
        ".zshrc" => "zsh",
        ".zprofile" => "zsh",
        ".zshenv" => "zsh",
        ".zlogin" => "zsh",
        ".envrc" => "sh",
        ".profile" => "sh",
        ".editorconfig" => "ini",
        ".npmrc" => "ini",
        ".pypirc" => "ini",
        ".flake8" => "ini",
        ".pylintrc" => "ini",
        ".coveragerc" => "ini",
        "caddyfile" => "conf",
        ".htaccess" => "conf",
        ".babelrc" => "json",
        ".swcrc" => "json",
        ".cursorrules" => "md",
        "readme" => "txt",
        "license" => "txt",
        "licence" => "txt",
        "changelog" => "txt",
        "codeowners" => "txt",
        ".nvmrc" => "txt",
        ".node-version" => "txt",
        ".python-version" => "txt",
        ".ruby-version" => "txt",
        ".tool-versions" => "txt",
        ".terraform-version" => "txt"
      }.freeze

      # Other extensions of a known type.
      EXTENSION_ALIASES = {
        "cer" => "crt",
        "mak" => "makefile",
        "mk" => "makefile",
        "sqlite3" => "sqlite"
      }.freeze

      # Name families, read only when the name does not end in a known
      # extension: ".env.local" is an env file and "Dockerfile.dev" a
      # Dockerfile, while "Dockerfile.md" is Markdown.
      NAME_PATTERNS = [
        [ /\A\.env\./, "env" ],
        [ /\A(docker|container)file\./, "dockerfile" ],
        [ /\A\.[\w-]+ignore\z/, "ignore" ]
      ].freeze

      MIME_PATTERN = %r{\A(application|audio|font|image|message|model|multipart|text|video)/[\w.+-]+\z}
      URL_ORIGIN = %r{\A[a-z][\w+.-]*://[^/]*}
      # A value ending in an extension or a slash carries no query or hash.
      # An extension has a letter, so "?v=1.2" is still a query.
      NAME_END = %r{(\.\d*[a-z][a-z\d]*|[\\/])\z}

      # Every extension the table knows.
      EXTENSION_NAMES = EXTENSIONS.keys.freeze

      # What a type resolves to: its key, family, label (nil for a family or
      # an empty file) and colour tone.
      Resolved = Struct.new(:type, :category, :label, :tone)

      class << self
        # Resolves a type (an extension "pdf" or ".docx", a family "image"
        # or "empty") to its key, family, label and tone. An unknown string
        # is a neutral file labelled with itself.
        def resolve(type = nil)
          key = type.to_s.strip.downcase.sub(/\A\.+/, "")
          return Resolved.new("empty", :empty, nil, CATEGORY_TONES[:empty]) if key.empty? || key == "empty"

          if (found = EXTENSIONS[key])
            return Resolved.new(key, found[:category], found[:label] || key.upcase, found[:tone])
          end
          return Resolved.new(key, key.to_sym, nil, CATEGORY_TONES[key.to_sym]) if FAMILIES.include?(key.to_sym)

          Resolved.new(key, :file, key.upcase, CATEGORY_TONES[:file])
        end

        # Resolves a file name, path, URL, bare extension or MIME type to a
        # type. A path ending in a slash is a folder; a well-known name
        # resolves to its type (Dockerfile, .env.local, go.mod, LICENSE); any
        # other name without an extension is "empty"; an unknown extension is
        # returned as is and renders neutral.
        #
        # @example
        #   Community::ReuiFileType::Types.get_file_type("Q3 report.xlsx") # => "xlsx"
        #   Community::ReuiFileType::Types.get_file_type("video/quicktime") # => "mov"
        def get_file_type(value)
          input = value.to_s.strip.downcase

          # A URL is read by its path, so a bare host is not a ".com" file. A
          # "?" or "#" can be part of a plain name ("invoice #12.pdf"), so
          # outside a URL it starts a query only when the value does not
          # already end like a name.
          if URL_ORIGIN.match?(input)
            input = input[/\A[^?#]*/].sub(URL_ORIGIN, "")
            return "empty" if input == "/"
          elsif !NAME_END.match?(input)
            input = input[/\A[^?#]*/]
          end
          return "empty" if input.empty?
          return "folder" if input.end_with?("/", "\\")

          mime = input.split(";", 2).first.to_s.strip
          return from_mime(mime) if MIME_PATTERN.match?(mime)

          name = input.split(%r{[\\/]}).last.to_s
          return FILE_NAMES[name] if FILE_NAMES.key?(name)

          dot = name.rindex(".")
          extension = dot ? name[(dot + 1)..] : name
          return EXTENSION_ALIASES[extension] if EXTENSION_ALIASES.key?(extension)

          unless EXTENSIONS.key?(extension)
            match = NAME_PATTERNS.find { |pattern, _| pattern.match?(name) }
            return match[1] if match
          end
          # No dot, or only a leading one: a bare extension or family ("pdf",
          # ".pdf", "image") resolves, anything else ("notes", ".hidden") has
          # no type.
          return resolve(extension).category == :file ? "empty" : extension if dot.nil? || dot.zero?

          extension.empty? ? "empty" : extension
        end

        # The family of any type, for grouping or filtering a file list.
        def get_file_type_category(type = nil)
          resolve(type).category
        end

        private

        def from_mime(mime)
          return MIME_TYPES[mime] if MIME_TYPES.key?(mime)

          family, subtype = mime.split("/")
          # A known extension after a dot makes it a storage key ("image/a.png").
          tail = subtype[(subtype.rindex(".") || -1) + 1..]
          return tail if subtype.include?(".") && EXTENSIONS.key?(tail)

          # A media subtype counts only inside its own family: audio/webm is audio.
          if EXTENSIONS.key?(subtype) &&
             (%w[application text].include?(family) || EXTENSIONS[subtype][:category].to_s == family)
            return subtype
          end

          MIME_FAMILIES.fetch(family, "empty")
        end
      end
    end
  end
end
