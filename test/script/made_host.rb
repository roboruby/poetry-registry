# frozen_string_literal: true

# A pilot host made for a test. The catalog's scripts read the places
# they stand on from Catalog's constants, so a test writes a host of its
# own, puts it there for the length of a block, and keeps nothing that
# was read of another.
require "fileutils"
require "tmpdir"
require_relative "../../script/catalog"

# A commit has git look after the repository in the background, and a test
# that removes its folder then can meet a file git is removing too. Said in
# the environment, this holds for every git a test starts and for those of
# the scripts it runs.
ENV.update("GIT_CONFIG_COUNT" => "1", "GIT_CONFIG_KEY_0" => "maintenance.auto", "GIT_CONFIG_VALUE_0" => "false")

module MadeHost
  PLACES = %i[ROOT ITEMS OUT POETRY_ROOT].freeze
  GEMFILE = %w[poetry-core poetry-ui poetry-motion poetry-charts].map { %(gem "#{_1}"\n) }.join

  # A gemspec as Poetry's gems write theirs: the gem ships what git
  # holds of its folder, and what a build left in dist.
  def gemspec(gem)
    <<~RUBY
      Gem::Specification.new do |spec|
        spec.name = "#{gem}"
        spec.version = "0"
        spec.summary = "A gem made for a test."
        spec.authors = [ "A test" ]
        spec.files = Dir.chdir(__dir__) { IO.popen(%w[git ls-files -z], err: File::NULL, &:read).split("\\x0") } + Dir.glob("dist/**/*", base: __dir__)
      end
    RUBY
  end

  # Writes +files+ (path to text) under +dir+.
  def write(dir, files)
    files.each do |path, text|
      FileUtils.mkdir_p(File.dirname(File.join(dir, path)))
      File.write(File.join(dir, path), text)
    end
  end

  # Writes a host under +dir+: its own +files+ and its +items+, each a
  # demo, or the files of its folder by path, where item.yml is what the
  # item declares past its name, and what stands under files/ is copied
  # into the host as poetry:add would write it.
  def host(dir, files: {}, items: {})
    write(dir, { "Gemfile" => GEMFILE }.merge(files))
    items.each do |name, folder|
      folder = { "demo.html.erb" => folder } if folder.is_a?(String)
      about = { "name" => name }.merge(folder.fetch("item.yml", {})).to_yaml
      write(File.join(dir, "registry/items", name), folder.merge("item.yml" => about))
      write(dir, folder.select { |path, _| path.start_with?("files/") }.transform_keys { _1.delete_prefix("files/") })
    end
  end

  # Runs the block with +root+ as the pilot host and +poetry+ as Poetry's
  # checkout, and puts back what stood there before.
  def standing(root, poetry: Catalog::POETRY_ROOT)
    places = PLACES.to_h { [ _1, Catalog.const_get(_1) ] }
    read = Catalog.instance_variables.to_h { [ _1, Catalog.instance_variable_get(_1) ] }
    put(ROOT: root, ITEMS: File.join(root, "registry/items"), OUT: File.join(root, "public/r"), POETRY_ROOT: poetry)
    yield
  ensure
    put(places)
    read.each { |name, value| Catalog.instance_variable_set(name, value) }
  end

  def put(places)
    places.each do |name, value|
      Catalog.send(:remove_const, name)
      Catalog.const_set(name, value)
    end
    [ Catalog, *%i[PoetryReach GroundReach DrawnReach].filter_map { Object.const_get(_1) if Object.const_defined?(_1) } ].each do |reader|
      reader.instance_variables.each { reader.remove_instance_variable(_1) }
    end
  end
end
