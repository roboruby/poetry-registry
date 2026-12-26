# frozen_string_literal: true

# script/test, which runs the tests here several at once: that each test
# runs once whatever the number of processes, and that no way a test can
# go wrong passes for a run that is well.
#
#   ruby test/script/test_test.rb
require "minitest/autorun"
require "open3"
require "rbconfig"
require "tmpdir"

class TestTest < Minitest::Test
  RUNNER = File.expand_path("../../script/test", __dir__)

  # Runs script/test over a file holding a suite with +body+. Answers what it printed, its exit status and the folder's
  # files a test left, by name.
  def ran(body, *flags)
    Dir.mktmpdir do |dir|
      file = File.join(dir, "made_test.rb")
      File.write(file, "require \"minitest/autorun\"\nHERE = #{dir.inspect}\nclass MadeTest < Minitest::Test\n#{body}\nend\n")
      said, status = Open3.capture2e({ "RUBYOPT" => nil }, RbConfig.ruby, RUNNER, file, *flags)
      [ said, status.exitstatus, Dir.children(dir).sort - [ "made_test.rb" ] ]
    end
  end

  def test_each_test_runs_once_whatever_the_number_of_processes
    body = (1..9).map { "def test_#{_1} = assert(File.write(File.join(HERE, \"ran-#{_1}-\#{Process.pid}\"), \"\").zero?)" }.join("\n")
    %w[1 4 40].each do |jobs|
      said, exit, left = ran(body, "--jobs", jobs)
      assert_equal 0, exit, said
      assert_includes said, "9 runs, 9 assertions, 0 failures, 0 errors, 0 skips"
      assert_equal (1..9).map(&:to_s), left.map { _1.split("-")[1] }, "with #{jobs} asked for"
      assert_operator left.map { _1.split("-").last }.uniq.size, :<=, [ jobs.to_i, 9 ].min
    end
  end

  def test_a_failure_an_error_and_a_skip_are_told_apart_and_named
    said, exit, = ran("def test_holds = assert(true)\ndef test_fails = assert_equal(1, 2)\ndef test_raises = raise(\"no\")\ndef test_skips = skip(\"later\")", "--jobs", "2")
    assert_equal 1, exit
    assert_includes said, "4 runs, 2 assertions, 1 failures, 1 errors, 1 skips"
    assert_match(/^Failure: MadeTest#test_fails \[.*made_test\.rb:5\]\nExpected: 1\n  Actual: 2$/, said)
    assert_match(/^Error: MadeTest#test_raises .*\nRuntimeError: no$/, said)

    assert_equal 0, ran("def test_skips = skip(\"later\")")[1], "a skip alone fails nothing"
  end

  # A process that ends early takes its test's answer with it, and a run that counted only the answers it got would pass.
  def test_a_test_whose_process_ends_fails_the_run_by_name
    said, exit, = ran("def test_holds = assert(true)\ndef test_ends = exit!(0)", "--jobs", "2")
    assert_equal 1, exit
    assert_includes said, "never answered: MadeTest#test_ends"

    said, exit, = ran("def test_ends = exit!(3)", "--jobs", "1")
    assert_equal 1, exit
    assert_includes said, "1 of 1 processes stopped before the end"
  end

  def test_a_run_with_nothing_to_run_does_not_pass
    said, exit, = ran("def test_holds = assert(true)", "--name", "no such name")
    assert_equal [ "no test to run\n", 1 ], [ said, exit ]
    said, exit, = ran("def test_holds = assert(true)\ndef test_other = assert(false)", "--name", "holds")
    assert_equal 0, exit, said
    assert_includes said, "1 runs, 1 assertions"
    assert_equal 1, Open3.capture2e(RbConfig.ruby, RUNNER, "no/such_test.rb").last.exitstatus
  end
end
