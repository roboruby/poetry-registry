// The code editor island: the original's editor, loaded as the original
// loads it, and either a plain editor that writes its text to the island's
// hidden input, or, given a document grant, one document shared live with
// everyone holding a grant for it, each person's caret and selection drawn
// in that person's colour.
//
// Adapted from Supabase UI's realtime-monaco (Apache-2.0, Copyright 2024
// Supabase): its component and its connect-on-mount hook, with the
// document session in place of the original's Supabase provider. The
// editor is Monaco (monaco-editor 0.55.1, MIT, Copyright (c) 2016 - present
// Microsoft Corporation), loaded from jsDelivr the way @monaco-editor/loader
// 1.7.0 loads it by default (MIT, Copyright (c) 2021 Suren Atoyan). The
// document syncs through yrby (yrby-client, MIT, Copyright (c) 2026 JP
// Camara) on Yjs (MIT, Copyright (c) 2023 Kevin Jahns), both the host's own
// importmap pins; the binding between them is y-monaco's, vendored beside
// this file.
//
// Props, from the server:
//   value      the text before the editor is up: the host's text, or with a
//              grant the document's text as the server has it
//   language   the editor's language id
//   theme      "auto" (the page's scheme), "light" or "dark"
//   options    editor options laid over the defaults
//   label      the editor's accessible name
//   document   { grant, name, channel, refresh }: the document, or absent
//   user       { name, color }: this person's name and caret colour
// and, from the island: input (the hidden input, or null) and focus.
//
// Without a grant nothing but the editor loads: no session, no socket, no
// document library. The island's root says where it is in data-state:
// loading, then ready (a plain editor) or syncing, then synced; failed when
// the editor could not load, closed when the document's session ended.

const VS = "https://cdn.jsdelivr.net/npm/monaco-editor@0.55.1/min/vs"
// The original's check on a caret colour before it reaches a stylesheet.
const HSL = /^hsl\(\d{1,3},\s*\d{1,3}%,\s*\d{1,3}%\)$/
const THEMES = { light: "vs", dark: "vs-dark" }
let loading

// The editor's loader, as the original's does it: its AMD loader script,
// the path to the editor's files, then the editor's main module. Once per
// page; the promise outlives Turbo visits. The editor makes its workers
// from blob: URLs that load the same files.
export function loadEditor() {
  return (loading ||= new Promise((resolve, reject) => {
    if (globalThis.monaco?.editor) return resolve(globalThis.monaco)
    const script = document.createElement("script")
    script.src = `${VS}/loader.js`
    script.onload = () => {
      const amd = globalThis.require
      amd.config({ paths: { vs: VS } })
      amd(["vs/editor/editor.main"], (loaded) => {
        const editor = loaded?.m || loaded
        globalThis.monaco = editor
        resolve(editor)
      }, reject)
    }
    script.onerror = () => reject(new Error(`could not load ${script.src}`))
    document.head.append(script)
  }).catch((error) => {
    loading = null
    throw error
  }))
}

export function mount(element, props) {
  let editor, binding, lease, caretStyle, stopCarets, stopScheme
  let disposed = false
  const state = (name) => { element.dataset.state = name }
  state("loading")
  // The shell, still, until the editor is up: the island hides the real one
  // as soon as this returns, and the editor takes a moment to load.
  const placeholder = element.parentElement?.querySelector(':scope > [data-slot="island-shell"]')?.cloneNode(true)
  if (placeholder) {
    placeholder.setAttribute("aria-hidden", "true")
    element.append(placeholder)
  }
  const collaborative = Boolean(props.document?.grant && props.document?.name)

  const ready = (async () => {
    const monaco = await loadEditor()
    if (disposed) return
    editor = monaco.editor.create(element, {
      value: props.value ?? "",
      language: props.language || "plaintext",
      theme: themeFor(props.theme),
      automaticLayout: true,
      ariaLabel: props.label || "Code editor",
      readOnly: collaborative, // until the document has synced
      ...props.options
    })
    placeholder?.remove()
    editor.getModel().setEOL(monaco.editor.EndOfLineSequence.LF)
    stopScheme = followScheme(monaco, props.theme)
    if (props.focus) editor.focus()
    // State leaves through the form as well: the hidden input holds the text.
    editor.onDidChangeModelContent(() => {
      if (props.input) props.input.value = editor.getValue()
    })
    if (!collaborative) return state("ready")

    state("syncing")
    const [{ DocumentSessionStore }, Y, { cable }, { monacoBinding }] = await Promise.all([
      import("yrby-client"), import("yjs"), import("@hotwired/turbo-rails"),
      import("community/islands/supabase_realtime_monaco_react/binding")
    ])
    if (disposed) return
    const consumer = await cable.getConsumer()
    if (disposed) return
    const { grant, name, channel, refresh } = props.document
    lease = DocumentSessionStore.for(consumer).acquire({ grant, name, channel, refresh })
    await lease.session.whenSynced
    if (disposed) return

    const { doc, provider } = lease.session
    const user = { name: String(props.user?.name || "Guest"), color: HSL.test(props.user?.color) ? props.user.color : randomColor() }
    lease.setPresence({ user })
    const MonacoBinding = monacoBinding(Y, monaco)
    binding = new MonacoBinding(doc.getText("monaco"), editor.getModel(), new Set([editor]), provider.awareness)
    ;[caretStyle, stopCarets] = carets(provider.awareness)
    lease.signal.addEventListener("abort", closed, { once: true })
    editor.updateOptions({ readOnly: false })
    if (props.input) props.input.value = editor.getValue()
    state("synced")
  })().catch((error) => {
    console.error("the code editor island did not start", error)
    state("failed")
  })

  // The session ended (a rejected grant, a discarded document): the editor
  // stops writing to it and can no longer be typed in.
  function closed() {
    unbind()
    editor?.updateOptions({ readOnly: true })
    state("closed")
  }

  function unbind() {
    stopCarets?.()
    caretStyle?.remove()
    binding?.destroy()
    binding = stopCarets = caretStyle = null
  }

  return {
    ready,
    update(next) {
      if (!editor) return
      if (next.theme !== props.theme) {
        props.theme = next.theme
        stopScheme?.()
        stopScheme = followScheme(globalThis.monaco, next.theme)
      }
      if (next.language && next.language !== editor.getModel().getLanguageId()) {
        globalThis.monaco.editor.setModelLanguage(editor.getModel(), next.language)
      }
    },
    unmount() {
      disposed = true
      placeholder?.remove()
      stopScheme?.()
      unbind()
      lease?.release() // edits not yet acknowledged keep sending
      editor?.getModel()?.dispose()
      editor?.dispose()
      editor = lease = null
    }
  }
}

// The editor's theme: the page's scheme for auto, which Poetry sets as the
// dark class on the root element.
function themeFor(theme) {
  if (THEMES[theme]) return THEMES[theme]
  return document.documentElement.classList.contains("dark") ? THEMES.dark : THEMES.light
}

// Keeps an auto editor's theme with the page's scheme. The editor has one
// theme per page, so the last editor to set it sets it for all.
function followScheme(monaco, theme) {
  monaco.editor.setTheme(themeFor(theme))
  if (THEMES[theme]) return null
  const observer = new MutationObserver(() => monaco.editor.setTheme(themeFor(theme)))
  observer.observe(document.documentElement, { attributes: true, attributeFilter: ["class"] })
  return () => observer.disconnect()
}

// The original's caret colours: one rule per other person, in that
// person's colour, rewritten when anyone's state changes.
function carets(awareness) {
  const style = document.createElement("style")
  style.setAttribute("data-monaco-y-cursors", "true")
  document.head.append(style)
  const paint = () => {
    let css = `
      .yRemoteSelection {
        background-color: var(--y-remote-selection-color, rgba(0, 0, 0, 0.2));
        opacity: 0.2;
      }
      .yRemoteSelectionHead {
        border-left: 2px solid var(--y-remote-selection-color, rgba(0, 0, 0, 0.7));
        margin-left: -1px;
        box-sizing: border-box;
      }
    `
    awareness.getStates().forEach((state, clientId) => {
      const color = state?.user?.color
      if (!HSL.test(color)) return
      css += `
      .yRemoteSelection-${clientId}, .yRemoteSelectionHead-${clientId} {
        --y-remote-selection-color: ${color};
      }
    `
    })
    style.textContent = css
  }
  paint()
  awareness.on("update", paint)
  return [style, () => awareness.off("update", paint)]
}

const randomColor = () => `hsl(${Math.floor(Math.random() * 360)}, 80%, 60%)`
