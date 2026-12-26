# frozen_string_literal: true

# script/proof_needs.rb: what an item may declare its demo cannot be drawn
# without, what a machine says it lacks, and which failures are set aside.
# Plain Ruby, with no host to start:
#
#   ruby test/script/proof_needs_test.rb
require "minitest/autorun"
require_relative "../../script/proof_needs"

class ProofNeedsTest < Minitest::Test
  REASON = "A shader draws every frame, and drawn in software the frames come too late for the probe."
  SHADER = { "name" => "shader", "proof" => { "needs" => { "graphics" => REASON } } }.freeze
  PLAIN = { "name" => "plain" }.freeze
  NEEDS = { "shader" => { "graphics" => REASON }, "card" => { "network" => "It asks another site for the post it shows." },
            "both" => { "graphics" => REASON, "network" => "It asks another site for its texture." } }.freeze

  def needs = ->(name) { NEEDS.fetch(name, {}) }

  def test_a_machine_that_says_nothing_lacks_nothing
    assert_equal [], ProofNeeds.lacks(nil)
    assert_equal [], ProofNeeds.lacks("")
    assert_equal [], ProofNeeds.lacks("  ")
  end

  def test_a_machine_names_what_it_lacks_apart_by_spaces_or_commas
    assert_equal %w[graphics network], ProofNeeds.lacks("graphics network")
    assert_equal %w[graphics network], ProofNeeds.lacks("graphics, network,graphics")
  end

  def test_a_machine_cannot_lack_what_no_item_may_declare
    error = assert_raises(ArgumentError) { ProofNeeds.lacks("graphics patience") }
    assert_match(/not patience/, error.message)
  end

  def test_an_item_declares_its_needs_with_their_reasons
    assert_equal({ "graphics" => REASON }, ProofNeeds.declared(SHADER))
    assert_equal({}, ProofNeeds.declared(PLAIN))
    assert_equal({}, ProofNeeds.declared("proof" => nil))
    assert_equal({}, ProofNeeds.declared("proof" => { "needs" => [ "graphics" ] }))
  end

  def test_the_rules_pass_an_item_that_declares_nothing_or_a_need_with_its_reason
    assert_equal [], ProofNeeds.problems(PLAIN)
    assert_equal [], ProofNeeds.problems(SHADER)
  end

  def test_the_rules_hold_the_field_to_its_shape
    [ nil, "graphics", [ "graphics" ], {}, { "needs" => nil }, { "needs" => {} }, { "needs" => [ "graphics" ] },
      { "needs" => { "graphics" => REASON }, "skip" => true } ].each do |proof|
      problems = ProofNeeds.problems("proof" => proof)
      assert_equal 1, problems.size, proof.inspect
      assert_match(/takes needs: alone/, problems.first)
    end
  end

  def test_the_rules_refuse_a_need_no_machine_can_lack
    problems = ProofNeeds.problems("proof" => { "needs" => { "patience" => REASON, "graphics" => REASON } })
    assert_equal 1, problems.size
    assert_match(/needs patience, which is not a need/, problems.first)
  end

  def test_the_rules_refuse_a_need_with_no_reason
    [ nil, "", "slow", true, 3 ].each do |reason|
      problems = ProofNeeds.problems("proof" => { "needs" => { "network" => reason } })
      assert_equal 1, problems.size, reason.inspect
      assert_match(/needs network with no reason/, problems.first)
    end
  end

  def test_a_failure_in_the_steps_a_browser_runs_is_set_aside_where_the_machine_lacks_the_need
    aside = ProofNeeds.set_aside({ "shader" => %w[probe probe saved] }, needs, %w[graphics network])
    assert_equal({ "shader" => { "steps" => %w[probe saved], "needs" => { "graphics" => REASON } } }, aside)
  end

  def test_nothing_is_set_aside_on_a_machine_that_lacks_nothing
    assert_equal({}, ProofNeeds.set_aside({ "shader" => %w[probe], "card" => %w[loads] }, needs, []))
  end

  def test_a_need_the_machine_has_sets_nothing_aside
    assert_equal({}, ProofNeeds.set_aside({ "card" => %w[loads saved] }, needs, %w[graphics]))
  end

  def test_an_item_that_declares_nothing_is_never_set_aside
    assert_equal({}, ProofNeeds.set_aside({ "plain" => %w[probe] }, needs, %w[graphics network]))
  end

  def test_a_failure_outside_the_browser_is_never_set_aside
    %w[build rules check install].each do |step|
      assert_equal({}, ProofNeeds.set_aside({ "shader" => [ "probe", step ] }, needs, %w[graphics]), step)
      assert_equal({}, ProofNeeds.set_aside({ "shader" => [ step ] }, needs, %w[graphics]), step)
    end
  end

  def test_only_the_needs_the_machine_lacks_are_named
    aside = ProofNeeds.set_aside({ "both" => %w[loads] }, needs, %w[network])
    assert_equal %w[network], aside.dig("both", "needs").keys
  end

  def test_the_items_that_failed_beside_one_set_aside_still_fail
    failed = { "shader" => %w[probe], "plain" => %w[probe], "card" => %w[rules] }
    assert_equal %w[shader], ProofNeeds.set_aside(failed, needs, %w[graphics network]).keys
  end

  def test_an_item_that_passed_though_it_declares_what_the_machine_lacks_is_named
    assert_equal({ "shader" => %w[graphics], "both" => %w[graphics] }, ProofNeeds.held(%w[shader plain card both], needs, %w[graphics]))
    assert_equal({}, ProofNeeds.held(%w[shader plain card both], needs, []))
  end

  def test_each_item_set_aside_is_printed_with_its_steps_its_need_and_its_reason
    aside = ProofNeeds.set_aside({ "shader" => %w[probe], "both" => %w[loads saved] }, needs, %w[graphics network])
    lines = ProofNeeds.lines(aside)
    assert_equal 2, lines.size
    assert_equal "  shader: probe; set aside, for want of a graphics processor (#{REASON})", lines.last
    assert_match(/\A  both: loads, saved; set aside, for want of a graphics processor \(.+\) and of an answer from a site outside the proof \(.+\)\z/,
                 lines.first)
  end

  def test_the_summary_counts_and_names_what_failed_what_is_set_aside_and_why
    aside = ProofNeeds.set_aside({ "shader" => %w[probe] }, needs, %w[graphics network])
    text = ProofNeeds.summary(what: "Part 3 of 12 of the catalog", ran: 178, failed: { "plain" => %w[loads loads axe] }, aside:,
                              held: { "card" => %w[network] }, lacks: %w[graphics network], seconds: 1349)
    assert_includes text, "**Part 3 of 12 of the catalog**: 178 items, 176 proven, 1 did not pass, 1 set aside, in 1349 s"
    assert_includes text, "| plain | loads, axe |"
    assert_includes text, "which lacks a graphics processor and an answer from a site outside the proof"
    assert_includes text, "| shader | probe | graphics | #{REASON} |"
    assert_includes text, "Passed here, though they declare what this machine lacks: card (network)."
    assert text.end_with?("\n")
  end

  def test_the_summary_of_a_run_where_all_passed_is_one_line
    text = ProofNeeds.summary(what: "Every item", ran: 1, failed: {}, aside: {}, held: {}, lacks: [], seconds: 12)
    assert_equal "**Every item**: 1 item, 1 proven, in 12 s\n\n", text
  end
end
