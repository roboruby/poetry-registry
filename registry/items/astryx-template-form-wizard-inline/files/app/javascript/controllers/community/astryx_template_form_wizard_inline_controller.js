// The inline wizard's browser work, nothing the server owns. The server
// renders the page as it first shows: every step in one vertical stepper,
// the first open and the rest waiting, each step's content once (hidden but
// the current one's), every field once (the two checked lists with the
// field's status seam, live_status: true), each automatic step's checks as
// a stepper nested in it, and the stepper again in templates, once for each
// look a step can take. This controller keeps them in step with the fields
// and the clock:
//
// - one rule set, a pure function of the fields, marks a human step broken
//   (its status in the stepper, its field's message while it is open, and
//   a count beside its button), and its button moves on only without one;
// - an automatic step runs itself: one check every tick, a beat after the
//   last, then the next step; a check that cannot pass (a job asking for
//   more memory than the runner has) fails the step and stops the chain,
//   with a banner leading back to the pipeline and a line saying setup is
//   paused;
// - going back into a step (its row, Back, the banner's button) throws
//   away every automatic result from there on;
// - a step before the current one collapses to what it settled, with Edit
//   or Run again; a step after it is disabled;
// - the hand-off is said in a polite live region, and focus stays put.
//
// A Turbo morph puts the server's markup back, so everything is written
// again after one.
//
// Adapted from Astryx's template-form-wizard-inline (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const FIELD = '[data-slot="field"]'
const STEPPER = '[data-slot="astryx-component-stepper"]'
const STEP = '[data-slot="astryx-component-stepper-step"]'
const TARGET = '[data-slot="astryx-component-stepper-target"]'
const INDICATOR = '[data-slot="astryx-component-stepper-indicator"]'
const LABEL = '[data-slot="astryx-component-stepper-label"]'
const STATUS_TEXT = '[data-slot="astryx-component-stepper-status-text"]'
const ACTIVE_STEP = "data-community--astryx-component-stepper-active-step-value"
const TOAST = "poetry--core--toast"
const MARK = "data-astryx-template-form-wizard-inline"

// The field's status seam: the values a host writes on its root.
const STATUS_VALUE = "data-community--astryx-component-field-status-value"
const MESSAGE_VALUE = "data-community--astryx-component-field-message-value"

// The lists that need at least one box ticked, and the word for each.
const REQUIRED = [ [ "triggers", "triggers_error" ], [ "jobs", "jobs_error" ] ]

export default class extends Controller {
  static targets = [ "form" ]
  static values = {
    id: String,
    steps: Array,
    repos: Object,
    triggers: Array,
    jobs: Array,
    runners: Object,
    timing: Object,
    words: Object,
    posts: Boolean
  }

  #active = 0
  #runs = new Map()
  #timer = null
  #timerKey = null
  #round = 0
  #posting = false

  connect() {
    this.#active = Number(this.#byId("steps")?.getAttribute(ACTIVE_STEP) ?? 0) || 0
    this.#reset(0)
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.#render()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.#render()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    clearTimeout(this.#timer)
    this.#timer = null
    this.#timerKey = null
  }

  // --- the controls ---------------------------------------------------------

  /** A human step's own button: on to the next step, unless it is broken; the last one enables. */
  confirm() {
    const last = this.stepsValue.length - 1
    if (this.#active > last) return
    if (Object.keys(this.#errors(this.#form())[this.#active]).length > 0) return

    if (this.#active === last) {
      if (this.postsValue) {
        this.#posting = true
        this.formTarget.requestSubmit()
        this.#posting = false
        return
      }
      this.#toast()
    }
    this.#active += 1
    this.#render()
  }

  /** Back, and the failure banner's way to the pipeline: the step in the press's step param. */
  goTo(event) {
    const index = Number(event.params?.step)
    if (Number.isInteger(index)) this.#goTo(index)
  }

  /** A press on a step's row in the outer stepper: the same trip back into it. */
  stepClick(event) {
    if (event.target !== this.#byId("steps")) return

    event.preventDefault()
    const index = Number(event.detail?.index)
    if (Number.isInteger(index)) this.#goTo(index)
  }

  /** Any edit: everything is derived again. */
  edited() {
    this.#render()
  }

  /** The form posts only when Enable continuous integration sends it. */
  submit(event) {
    if (!this.#posting) event.preventDefault()
  }

  // --- the flow -------------------------------------------------------------

  // Re-entering a step throws away every automatic result from it on: they
  // were reckoned from answers now open for editing.
  #goTo(index) {
    this.#active = index
    this.#reset(index)
    this.#round += 1
    this.#render()
  }

  #reset(from) {
    this.stepsValue.forEach((step, index) => {
      if (step.kind === "auto" && index >= from) this.#runs.set(index, { status: "idle", done: 0 })
    })
  }

  // A step's phase: passed, failed, running or pending.
  #phase(index) {
    if (this.stepsValue[index]?.kind !== "auto") return index < this.#active ? "passed" : "pending"

    const run = this.#runs.get(index)
    if (run?.status === "failed" || run?.status === "passed") return run.status
    return index === this.#active ? "running" : "pending"
  }

  // One timer at a time: a tick of the current automatic step's next check,
  // or, once they are all through, the beat before it passes. A new timer
  // starts only when the step, its count or the round changes.
  #schedule(facts) {
    const index = this.#active
    const run = this.#runs.get(index)
    const key = run?.status === "idle" ? `${this.#round}:${index}:${run.done}` : null
    if (key === this.#timerKey) return

    clearTimeout(this.#timer)
    this.#timer = null
    this.#timerKey = key
    if (key === null) return

    if (run.done >= this.#checks(index, facts).length) {
      this.#timer = setTimeout(() => this.#settle(index), this.timingValue.settle)
    } else {
      this.#timer = setTimeout(() => this.#tick(index), this.timingValue.tick)
    }
  }

  // A check lands, or the one that cannot pass fails the step, which
  // schedules nothing more: the chain stops there.
  #tick(index) {
    this.#timer = null
    this.#timerKey = null
    const run = this.#runs.get(index)
    if (index !== this.#active || run?.status !== "idle") return

    const failing = this.#failingRow(index, this.#facts(this.#form()))
    this.#runs.set(index, run.done === failing ? { ...run, status: "failed" } : { ...run, done: run.done + 1 })
    this.#render()
  }

  // The step passes and hands on to the next.
  #settle(index) {
    this.#timer = null
    this.#timerKey = null
    const run = this.#runs.get(index)
    if (index !== this.#active || run?.status !== "idle") return

    this.#runs.set(index, { ...run, status: "passed" })
    this.#active = index + 1
    this.#render()
  }

  #toast() {
    const name = `${this.idValue}-enabled`
    document.querySelectorAll(`[data-astryx-template-form-wizard-inline-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast`, toaster: null } }))
  }

  // --- what the fields say --------------------------------------------------

  #form() {
    const ticked = (key) => Array.from(this.#byId(key)?.querySelectorAll('input[type="checkbox"]:checked') ?? [], (input) => input.value)
    const chosen = (key) => this.#byId(key)?.closest('[data-slot="astryx-component-selector"]')
      ?.querySelector('[data-slot="astryx-component-selector-value"]')?.value ?? ""
    return {
      repo: chosen("repo"),
      triggers: ticked("triggers"),
      jobs: ticked("jobs"),
      runner: this.#byId("runner")?.querySelector('input[type="radio"]:checked')?.value ?? "",
      node: chosen("node")
    }
  }

  // What the answers come to: the repository, the runner, the jobs chosen,
  // the job the runner is too small for, and every figure the words fill.
  #facts(form) {
    const words = this.wordsValue
    const repo = this.reposValue[form.repo] ?? Object.values(this.reposValue)[0]
    const runner = this.runnersValue[form.runner] ?? Object.values(this.runnersValue)[0]
    const jobs = this.jobsValue.filter((job) => form.jobs.includes(job.id))
    const starved = jobs.find((job) => job.memory > runner.memory) ?? null
    const picked = this.triggersValue.filter((trigger) => form.triggers.includes(trigger.id))
    const triggers = picked.length === 0
      ? words.nothing_yet
      : picked.map((trigger) => trigger.label.toLowerCase()).join(words.trigger_join)
        .replace(words.default_branch, fill(words.named_branch, { branch: repo.branch }))
    const seconds = this.timingValue.trial_seconds + jobs.reduce((total, job) => total + job.seconds, 0)
    return {
      repo,
      runner,
      jobs,
      starved,
      values: {
        repo: repo.name,
        triggers,
        lockfile: repo.lockfile,
        runner: runner.label.toLowerCase(),
        memory: runner.memory,
        node: form.node,
        jobs: fill(jobs.length === 1 ? words.job_one : words.job_many, { count: jobs.length }),
        duration: duration(seconds),
        package_manager: repo.package_manager,
        test_runner: repo.test_runner,
        tests: repo.tests
      }
    }
  }

  // An automatic step's checks as it would run them now.
  #checks(index, facts) {
    const step = this.stepsValue[index]
    const rows = (step?.checks ?? []).map((check) => fill(check, facts.values))
    if (step?.per_job) rows.push(...facts.jobs.map((job) => fill(step.per_job, { job: job.label.toLowerCase() })))
    return rows
  }

  // The check that cannot pass: the starved job's, in a step with a check
  // per job; -1 when every check can.
  #failingRow(index, facts) {
    const step = this.stepsValue[index]
    if (!step?.per_job || !facts.starved) return -1

    return (step.checks ?? []).length + facts.jobs.indexOf(facts.starved)
  }

  // One rule set, keyed by step: a list that needs a tick and has none
  // breaks the step whose content holds it.
  #errors(form) {
    const errors = this.stepsValue.map(() => ({}))
    for (const [ key, word ] of REQUIRED) {
      if (form[key].length > 0) continue

      const panel = this.#byId(key)?.closest(`[${MARK}-panel]`)
      const index = panel ? Number(panel.getAttribute(`${MARK}-panel`)) : -1
      if (errors[index]) errors[index][key] = this.wordsValue[word]
    }
    return errors
  }

  // --- writing it down ------------------------------------------------------

  #render() {
    const words = this.wordsValue
    const steps = this.stepsValue
    const active = this.#active
    const done = active >= steps.length
    const form = this.#form()
    const facts = this.#facts(form)
    const errors = this.#errors(form)
    const current = done ? {} : errors[active]

    // The outer stepper: progress, each step's look, the disabled steps,
    // the collapsed steps' summaries and the open step's content.
    setAttr(this.#byId("steps"), ACTIVE_STEP, String(active))
    steps.forEach((step, index) => {
      const phase = this.#phase(index)
      const broken = Object.keys(errors[index]).length > 0
      const look = phase === "failed" ? "failed" : phase === "running" ? "running" : broken ? "error" : phase === "passed" ? "success" : "plain"
      const element = this.#stepOf(this.#byId("steps"), index)
      this.#paint(element, look, progressOf(index, active))
      this.#disable(element, index > active)

      const summary = index < active ? fill(step.summary, facts.values) : null
      this.#marks("end", index).forEach((end) => hide(end, summary === null))
      if (summary !== null) this.#writeFigure(`summary-${index}`, summary)
      this.#marks("panel", index).forEach((panel) => hide(panel, index !== active))

      const count = index === active ? Object.keys(current).length : 0
      this.#marks("count", index).forEach((box) => {
        hide(box, count === 0)
        if (count > 0) setText(box.querySelector('[data-slot="astryx-component-field-status-content"] > span:last-child'),
          count === 1 ? words.problem_one : fill(words.problem_many, { count }))
      })

      if (step.kind === "auto") this.#renderChecks(index, facts)
    })

    // The open step's field messages, and nothing on a step not open.
    for (const [ key ] of REQUIRED) this.#status(key, current[key])

    setText(this.#byId("repo-desc"), fill(words.repo_description, { description: facts.repo.description, branch: facts.repo.branch }))
    this.#writeFigure("review-repo", facts.repo.name)
    this.#writeFigure("review-triggers", facts.values.triggers)
    this.#writeFigure("review-runner", fill(words.review_runner, { runner: facts.runner.label, memory: facts.runner.memory, node: form.node }))
    this.#writeFigure("review-toolchain", fill(words.review_toolchain, facts.values))

    const auto = !done && steps[active].kind === "auto"
    const state = this.#phase(active) === "failed" ? words.failed : words.running
    this.#writeFigure("live", done ? words.live_done : auto ? fill(words.live_step, { step: steps[active].label, state }) : "")
    const paused = Array.from(this.#runs.values()).some((run) => run.status === "failed")
    this.#marks("paused").forEach((line) => hide(line, !paused))

    this.#schedule(facts)
  }

  // An automatic step's checks: their words, how many there are, how far
  // the run has got, and the failure's banner.
  #renderChecks(index, facts) {
    const stepper = this.#byId(`checks-${index}`)
    const run = this.#runs.get(index)
    if (!stepper || !run) return

    const rows = this.#checks(index, facts)
    const failed = run.status === "failed"
    setAttr(stepper, ACTIVE_STEP, String(run.done))
    this.#stepsOf(stepper).forEach((row, at) => {
      hide(row, at >= rows.length)
      if (at >= rows.length) return

      setText(own(row, LABEL), rows[at])
      const look = at < run.done ? "success" : at === run.done ? (failed ? "failed" : "running") : "plain"
      this.#paint(row, look, progressOf(at, run.done))
    })

    const words = this.wordsValue
    const starved = facts.starved
    this.#marks("failure", index).forEach((box) => {
      const shown = failed && starved !== null
      hide(box, !shown)
      if (!shown) return

      setText(box.querySelector('[data-slot="astryx-component-banner-title"]'), fill(words.failure_title, { job: starved.label }))
      setText(box.querySelector('[data-slot="astryx-component-banner-description"]'),
        fill(words.failure_description, { need: starved.memory, runner: facts.runner.label.toLowerCase(), has: facts.runner.memory }))
    })
  }

  // --- a step's look ----------------------------------------------------------

  // A step's look (plain, success, error, running or failed) is the model
  // stepper's step at the same index: its glyph, its status on the step, its
  // indicator and its label, its status word and its button's names. Copied
  // only when the look changes; what follows the step's progress is written
  // every time.
  #paint(step, look, progress) {
    if (!step) return

    // The server draws every step plain: no status, the automatic glyph.
    const drawn = step.getAttribute(`${MARK}-look`) ??
      (!step.hasAttribute("data-status") && step.getAttribute("data-indicator") === "auto" ? "plain" : null)
    if (drawn !== look) {
      const model = this.#byId(`model-${look}`)?.content?.querySelector(`${STEP}[data-index="${step.getAttribute("data-index")}"]`)
      if (!model) return

      const status = model.getAttribute("data-status")
      for (const part of [ step, ...ownAll(step, `${INDICATOR}, ${LABEL}`) ]) setAttr(part, "data-status", status)

      const glyph = own(model, INDICATOR)
      const indicator = own(step, INDICATOR)
      if (glyph && indicator) {
        indicator.replaceChildren(...Array.from(glyph.childNodes, (node) => node.cloneNode(true)))
        setAttr(indicator, "data-indicator", glyph.getAttribute("data-indicator"))
        setAttr(step, "data-indicator", glyph.getAttribute("data-indicator"))
      }

      const word = own(model, STATUS_TEXT)
      const text = own(step, STATUS_TEXT)
      if (word && text) {
        setText(text, word.textContent)
        setAttr(text, "data-progress", word.hasAttribute("data-progress") ? progress : null)
      }

      const named = own(model, TARGET)
      const target = own(step, TARGET)
      if (named?.hasAttribute("data-name") && target?.hasAttribute("data-name")) {
        setAttr(target, "data-name", named.getAttribute("data-name"))
        setAttr(target, "data-completed-name", named.getAttribute("data-completed-name"))
      }
    }
    setAttr(step, `${MARK}-look`, look)

    const text = own(step, STATUS_TEXT)
    if (text?.hasAttribute("data-progress")) setAttr(text, "data-progress", progress)
    const target = own(step, TARGET)
    if (target?.hasAttribute("data-name")) {
      setAttr(target, "aria-label", target.getAttribute(progress === "completed" ? "data-completed-name" : "data-name"))
    }
  }

  // A step past the current one takes no press: dimmed, and its button
  // aria-disabled, which keeps its tab stop.
  #disable(step, disabled) {
    if (!step) return

    for (const part of [ step, ...ownAll(step, `${INDICATOR}, ${LABEL}`) ]) setAttr(part, "data-disabled", disabled ? "" : null)
    const target = own(step, TARGET)
    if (target?.tagName === "BUTTON") setAttr(target, "aria-disabled", disabled ? "true" : null)
  }

  // Writes a field's status and message values (the field draws the
  // status from them); nothing is written that already holds.
  #status(key, message) {
    const field = this.#byId(key)?.closest(FIELD)
    if (!field) return

    setAttr(field, MESSAGE_VALUE, message || "")
    setAttr(field, STATUS_VALUE, message ? "error" : "")
  }

  // --- small parts ------------------------------------------------------------

  #byId(key) {
    return document.getElementById(`${this.idValue}-${key}`)
  }

  #marks(name, value = "") {
    return this.element.querySelectorAll(`[${MARK}-${name}="${value}"]`)
  }

  #writeFigure(name, text) {
    this.#marks("figure", name).forEach((element) => setText(element, text))
  }

  // A stepper's own steps, not a nested stepper's.
  #stepsOf(stepper) {
    return stepper ? Array.from(stepper.querySelectorAll(STEP)).filter((step) => step.closest(STEPPER) === stepper) : []
  }

  #stepOf(stepper, index) {
    return this.#stepsOf(stepper).find((step) => Number(step.getAttribute("data-index")) === index) ?? null
  }
}

// The step's own parts matching a selector, not a nested stepper's.
function ownAll(step, selector) {
  return Array.from(step.querySelectorAll(selector)).filter((element) => element.closest(STEP) === step)
}

function own(step, selector) {
  return ownAll(step, selector)[0] ?? null
}

function progressOf(index, active) {
  return index === active ? "in-progress" : index < active ? "completed" : "not-started"
}

function hide(element, hidden) {
  if (element && element.hidden !== hidden) element.hidden = hidden
}

function setAttr(element, name, value) {
  if (!element) return
  if (value === null || value === undefined) {
    if (element.hasAttribute(name)) element.removeAttribute(name)
  } else if (element.getAttribute(name) !== String(value)) {
    element.setAttribute(name, String(value))
  }
}

function setText(element, text) {
  if (element && element.textContent !== text) element.textContent = text
}

function fill(template, values) {
  return String(template ?? "").replace(/%\{(\w+)\}/g, (_, key) => String(values[key] ?? ""))
}

// "7m 21s": the trial run's time, summed from the jobs that ran.
function duration(seconds) {
  return seconds < 60 ? `${seconds}s` : `${Math.floor(seconds / 60)}m ${String(seconds % 60).padStart(2, "0")}s`
}
