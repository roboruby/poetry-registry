source "https://rubygems.org"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 8.1.4"
# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"
# Use sqlite3 as the database for Active Record
gem "sqlite3", ">= 2.1"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 5.0"
# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem "importmap-rails"
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"
# Use Tailwind CSS [https://github.com/rails/tailwindcss-rails]
gem "tailwindcss-rails"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
# gem "bcrypt", "~> 3.1.7"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  # Audits gems for known security defects (use config/bundler-audit.yml to ignore issues)
  gem "bundler-audit", require: false

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Omakase Ruby styling [https://github.com/rails/rubocop-rails-omakase/]
  gem "rubocop-rails-omakase", require: false
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"
end

# The Poetry family from the sibling checkout, so every item proves
# against the tree that becomes the next release, never a published gem
# that lags it; the CI checks that tree out beside this repository.
# POETRY_ROOT points elsewhere when the checkout is not a sibling. The
# default is relative (Bundler reads it from this file's folder), so the
# lock records ../poetry and no machine's own path.
poetry_root = ENV.fetch("POETRY_ROOT", "../poetry")
gem "poetry", path: poetry_root
%w[poetry-core poetry-lucide poetry-ui poetry-charts poetry-motion poetry-island].each do |name|
  gem name, path: File.join(poetry_root, "gems", name)
end

# Poetry's code block highlights with rouge when the host has it. The
# pilot host has it, so the demos and screenshots of the items that show
# code are highlighted; an item that needs it names it in its own
# dependencies.
gem "rouge"
# Rails as a Yjs server over Action Cable: the collaborative islands' probes
# (supabase-realtime-monaco-nextjs, supabase-realtime-flow-nextjs) edit one
# document from two browsers here. Pinned exactly, as those ports document.
gem "yrby", "0.10.0"
gem "yrby-rails", "0.9.0"

group :development, :test do
  # poetry:check parses ERB with herb
  gem "herb"
  # script/screenshot_registry drives headless Chrome
  gem "ferrum", require: false
  # script/axe_registry audits each demo with the axe this gem carries
  gem "axe-core-api", require: false
end
