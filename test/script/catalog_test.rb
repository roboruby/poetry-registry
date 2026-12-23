# frozen_string_literal: true

# script/catalog.rb: which items a change to the pilot host's files
# reaches. Plain Ruby, with no host to start; the host a test reads is
# made here, with git:
#
#   ruby test/script/catalog_test.rb
require "minitest/autorun"
require_relative "made_host"

class CatalogTest < Minitest::Test
  include MadeHost

  # A host made for the test and committed, as git holds it once the block
  # that is given has changed it: what Catalog.changed lists since then.
  def changed(files: {}, items: {})
    Dir.mktmpdir do |dir|
      git = lambda do |*command|
        system("git", "-C", dir, "-c", "user.name=A test", "-c", "user.email=test@example.com", "-c", "commit.gpgsign=false", *command,
               out: File::NULL, exception: true)
      end
      host(dir, files: files, items: items)
      git.("init", "--quiet")
      git.("add", "--all")
      git.("commit", "--quiet", "--message", "As it was")
      yield dir, git
      standing(dir) { Catalog.changed }
    end
  end

  def test_a_file_that_moves_changed_at_the_path_it_left_and_at_the_one_it_took
    probe = "expect(page).to have_text(\"Plain.\")\nexpect(page).to have_no_text(\"Fancy.\")\n"
    items = { "left" => { "demo.html.erb" => "<p>Plain.</p>\n", "probe.rb" => probe }, "took" => "<p>Plain.</p>\n", "still" => "<p>Plain.</p>\n" }
    reached, shared, = changed(items: items) { |_, git| git.("mv", "registry/items/left/probe.rb", "registry/items/took/probe.rb") }
    assert_equal %w[left took], reached
    assert_empty shared
    reached, shared, = changed(files: { "app/views/pilot/_frame.html.erb" => "<main>\n  <%= yield %>\n</main>\n" }, items: items) do |_, git|
      git.("mv", "app/views/pilot/_frame.html.erb", "registry/items/took/together.html.erb")
    end
    assert_equal %w[took], reached
    assert_equal %w[app/views/pilot/_frame.html.erb], shared, "what every item stood on is gone from where it was"
  end

  def test_a_change_is_an_items_the_grounds_or_every_items
    items = { "one" => { "demo.html.erb" => "<p>One.</p>\n", "files/app/components/community/one/component.rb" => "One = 1\n" }, "two" => "<p>Two.</p>\n" }
    files = { "app/assets/tailwind/poetry/theme.css" => ":root {}\n", "config/routes.rb" => "Rails.application.routes.draw {}\n", "README.md" => "A host.\n" }
    reached, shared, ground = changed(files: files, items: items) do |dir, _|
      write(dir, "app/components/community/one/component.rb" => "One = 2\n", "app/assets/tailwind/poetry/theme.css" => ":root { color: red }\n",
                 "config/routes.rb" => "Rails.application.routes.draw { root \"pilot#index\" }\n", "README.md" => "A host, said again.\n",
                 "registry/items/two/probe.rb" => "expect(page).to have_text(\"Two.\")\n")
    end
    assert_equal %w[one two], reached
    assert_equal %w[config/routes.rb], shared
    assert_equal %w[app/assets/tailwind/poetry/theme.css], ground
  end
end
