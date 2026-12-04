# frozen_string_literal: true

# How a community item is named (script/check_registry holds every item
# to it, script/item_name prints it for a port about to be written).
#
# A port is named for its library and for the item it came from: the
# library's key, then the origin's own name for the item. @kibo-ui's
# contribution-graph is kibo-ui-contribution-graph, installed as
# @poetry/kibo-ui-contribution-graph and rendered by
# kibo_ui_contribution_graph. Nobody picks a name, two libraries' items
# of one name never meet, and the name says where the item came from.
#
# The key is the namespace the library registered, as it stands: kibo-ui,
# never kibo. Leading digits are spelled, since a Ruby name cannot begin
# with one (8bitcn is eight-bitcn), and registry/keys.yml sets a key by
# hand where that reads badly or where two libraries' names would meet.
#
# An item made for Poetry has no library: it keeps a plain name, and its
# helper carries community_.
require "json"
require "yaml"
require "open3"

module Naming
  ROOT = File.expand_path("..", __dir__)
  DIGITS = %w[zero one two three four five six seven eight nine].freeze
  # The keys no library may have: the first word of Poetry's own helpers,
  # and of the helpers of items made for Poetry.
  RESERVED = %w[poetry community].freeze

  module_function

  # The keys set by hand, by namespace ("@23rd" => "twenty-third").
  def keys
    @keys ||= begin
      path = File.join(ROOT, "registry/keys.yml")
      (File.file?(path) && YAML.safe_load_file(path)) || {}
    end
  end

  # Lowercase words and numbers joined by dashes.
  def kebab(text)
    text.to_s.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/\A-+|-+\z/, "")
  end

  # A library's key, from the namespace it registered ("@kibo-ui").
  def key(registry)
    keys.fetch(registry) do
      kebab(registry).sub(/\A\d+/) { |digits| "#{digits.chars.map { DIGITS[_1.to_i] }.join("-")}-" }.squeeze("-").delete_suffix("-")
    end
  end

  # A port's name: its library's key, then the origin's name for the item.
  def name(registry, item) = "#{key(registry)}-#{kebab(item)}"

  def snake(name) = name.tr("-", "_")

  # The view helper. A port's is its name; an item made for Poetry
  # carries community_.
  def helper(name, port:) = port ? snake(name) : "community_#{snake(name)}"

  # The module under Community:: (KiboUiContributionGraph).
  def constant(name) = name.split("-").map(&:capitalize).join

  # The folder under app/components/community/, the one Rails derives
  # from the class: rating-03 is Rating03, whose folder is rating03.
  def folder(name)
    constant(name).gsub(/([A-Z]+)(?=[A-Z][a-z])|([a-z\d])(?=[A-Z])/) { "#{Regexp.last_match(1) || Regexp.last_match(2)}_" }.downcase
  end

  # The root's data-slot, which Poetry derives from the class.
  def slot(name) = folder(name).tr("_", "-")

  # The view helpers a Rails app with the Poetry family has before any
  # community item, read from the pilot host. "all" is every name a view
  # answers to (a helper named format or raise breaks a view); "named"
  # leaves out what every Ruby object answers to.
  def view_helpers
    # A script that loaded the catalog reads what the pilot host last said
    # (script/catalog.rb keeps it while the host stands as it was asked).
    return @view_helpers ||= Catalog.host_facts.fetch("view_helpers") if defined?(Catalog)

    @view_helpers ||= begin
      output, status = Open3.capture2("bin/rails", "runner", <<~RUBY, chdir: ROOT)
        view = ApplicationController.helpers
        items = Poetry::Core::HostHelpers.sync_now!
        all = (view.methods + view.private_methods).map(&:to_s).grep(/\\A[a-z_][a-z0-9_]*[?!]?\\z/).uniq - items
        every = (Object.instance_methods + Object.private_instance_methods).map(&:to_s)
        puts JSON.generate("all" => all.sort, "named" => (all - every).sort)
      RUBY
      abort "could not read the pilot host's view helpers" unless status.success?
      JSON.parse(output.lines.last)
    end
  end

  # Why a library cannot have this key, or nil. Every helper of its items
  # begins with the key, so a key that begins a helper of Rails or Poetry
  # (form, link, poetry) would make helpers that read as theirs, and one
  # day be theirs.
  def key_problem(key)
    return "the key #{key} is not a Ruby name (a letter first, then letters, numbers and dashes)" unless key.match?(/\A[a-z][a-z0-9]*(-[a-z0-9]+)*\z/)
    return "the key #{key} is reserved" if RESERVED.include?(key)

    taken = view_helpers.fetch("named").select { _1.start_with?("#{snake(key)}_") }
    return if taken.empty?

    "the key #{key} begins #{taken.first(3).join(", ")}#{" and #{taken.size - 3} more" if taken.size > 3}, " \
      "view helpers of Rails or Poetry; set another key in registry/keys.yml"
  end

  # Why an item cannot have this helper, or nil.
  def helper_problem(helper)
    "the helper #{helper} is already a view helper of Rails or Poetry" if view_helpers.fetch("all").include?(helper)
  end
end
