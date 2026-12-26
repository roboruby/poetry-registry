# frozen_string_literal: true

# What an item's demo needs of the machine that proves it, beyond a
# browser, and what a proof does on a machine that lacks it.
#
# A few demos cannot be drawn everywhere. A shader wants a graphics
# processor: a machine without one draws it in software, too slowly for
# the frames its probe waits for. A card that asks another site for what
# it shows is refused where that site refuses the machine's address. Such
# an item says so in its item.yml, each need with its reason:
#
#   proof:
#     needs:
#       graphics: A shader draws every frame, and drawn in software the frames come too late for the probe.
#
# A machine says what it lacks in PROOF_LACKS (the Check workflow says it
# for its runners; a laptop says nothing and lacks nothing). The proof
# draws every item all the same. An item that fails only in the steps a
# browser runs, on a machine that lacks what the item declares, is set
# aside: named with those steps, the need and the reason in what the run
# prints and in its summary, not recorded as proven, and no failure of
# the run. One that passes is proven like any other, and the run says so.
#
# Nothing else is set aside. The build, the rules, poetry:check and the
# install hold on every machine, and so does an item that declares
# nothing, or only what the machine has. An item whose demo shows such an
# item declares the need itself.
#
# A need says what a demo cannot be drawn without. It is no place for a
# demo that is slow, or a probe that holds a width only one font gives:
# those are mended.
module ProofNeeds
  # The needs an item may declare, and what each is of a machine.
  NEEDS = {
    "graphics" => "a graphics processor",
    "network" => "an answer from a site outside the proof"
  }.freeze
  # The steps a browser runs: the only ones a need sets aside.
  DRAWN = %w[loads probe axe saved].freeze
  # A reason is a sentence: at least this many characters.
  REASON = 30

  module_function

  # What the machine lacks, as it says: needs by name, apart by spaces or commas.
  def lacks(said = ENV["PROOF_LACKS"])
    words = said.to_s.split(/[\s,]+/).reject(&:empty?).uniq
    stray = words - NEEDS.keys
    raise ArgumentError, "PROOF_LACKS takes #{NEEDS.keys.join(", ")}, not #{stray.join(", ")}" if stray.any?

    words
  end

  # The needs an item.yml declares, each with its reason; none for most items.
  def declared(item)
    needs = item["proof"].is_a?(Hash) ? item["proof"]["needs"] : nil
    needs.is_a?(Hash) ? needs.to_h { |need, reason| [ need.to_s, reason.to_s.strip ] } : {}
  end

  # What is wrong with an item.yml's proof: field, for the rules.
  def problems(item)
    return [] unless item.key?("proof")

    proof = item["proof"]
    shape = "proof: takes needs: alone, and under it each need with its reason (script/proof_needs.rb)"
    return [ shape ] unless proof.is_a?(Hash) && proof.keys == [ "needs" ] && proof["needs"].is_a?(Hash) && proof["needs"].any?

    proof["needs"].filter_map do |need, reason|
      if !NEEDS.key?(need.to_s) then "proof: needs #{need}, which is not a need a machine can lack (#{NEEDS.keys.join(", ")})"
      elsif !reason.is_a?(String) || reason.strip.size < REASON
        "proof: needs #{need} with no reason: say in a sentence what the demo cannot be drawn without"
      end
    end
  end

  # Of the items that failed (name => steps), those set aside on a machine
  # that lacks +lacks+: each failed only in steps a browser runs, and
  # declares a need the machine lacks. +needs+ answers an item's declared
  # needs by name. Each is given with its steps and with the needs it is
  # set aside for and their reasons.
  def set_aside(failed, needs, lacks)
    failed.to_h.filter_map do |name, steps|
      missing = needs.(name).slice(*lacks)
      next if missing.empty? || steps.empty? || (steps - DRAWN).any?

      [ name, { "steps" => steps.uniq, "needs" => missing } ]
    end.to_h
  end

  # Of the items that passed, those that declare a need the machine lacks:
  # proven all the same, and worth a line, since the need may be gone.
  def held(passed, needs, lacks)
    passed.to_h { |name| [ name, needs.(name).keys & lacks ] }.reject { |_, missing| missing.empty? }
  end

  # The items set aside as the run prints them, one to a line.
  def lines(aside)
    aside.sort.map do |name, entry|
      "  #{name}: #{entry["steps"].join(", ")}; set aside, for want of #{wants(entry["needs"])}"
    end
  end

  # A need with its reason, as a line says it.
  def wants(needs)
    needs.map { |need, reason| "#{NEEDS.fetch(need)} (#{reason})" }.join(" and of ")
  end

  # What a run did, for a page that shows Markdown: the counts, the items
  # that did not pass with their steps, the items set aside with their
  # needs and reasons, and the items that passed though they declare what
  # the machine lacks.
  def summary(what:, ran:, failed:, aside:, held:, lacks:, seconds:)
    proven = ran - failed.size - aside.size
    counts = [ "#{proven} proven", ("#{failed.size} did not pass" if failed.any?), ("#{aside.size} set aside" if aside.any?) ].compact
    text = [ "**#{what}**: #{ran} #{ran == 1 ? "item" : "items"}, #{counts.join(", ")}, in #{seconds} s", "" ]
    if failed.any?
      text += [ "Did not pass:", "", "| Item | Steps |", "| --- | --- |" ]
      text += failed.sort.map { |name, steps| "| #{name} | #{steps.uniq.join(", ")} |" }
      text << ""
    end
    if aside.any?
      text += [ "Set aside: not proven on this machine, which lacks #{lacks.map { NEEDS.fetch(_1) }.join(" and ")}. " \
                "A machine that has what they need proves them.", "", "| Item | Steps that failed | Needs | Why |", "| --- | --- | --- | --- |" ]
      text += aside.sort.map do |name, entry|
        "| #{name} | #{entry["steps"].join(", ")} | #{entry["needs"].keys.join(", ")} | #{entry["needs"].values.join(" ").gsub("|", "/")} |"
      end
      text << ""
    end
    if held.any?
      text += [ "Passed here, though they declare what this machine lacks: " \
                "#{held.sort.map { |name, missing| "#{name} (#{missing.join(", ")})" }.join(", ")}.", "" ]
    end
    "#{text.join("\n")}\n"
  end
end
