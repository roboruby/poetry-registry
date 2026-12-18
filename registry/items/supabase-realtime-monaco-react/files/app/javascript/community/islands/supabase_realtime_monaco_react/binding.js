// The editor-to-Yjs binding: keeps a Y.Text and an editor's model equal,
// keeps each editor's selection where it was when a remote edit lands, and
// draws every other person's selection and caret from the awareness state.
//
// Vendored from y-monaco 0.1.6 (src/y-monaco.js) with lib0 0.2.117's
// createMutex, both MIT, Copyright (c) 2019 Kevin Jahns
// <kevin.jahns@protonmail.com>. Changed from the package: it imports
// nothing. It is given the Yjs module (yrby's pin, so the page has one Yjs)
// and the editor's namespace (the one the editor's own loader put on the
// page), where the package imports both, and the editor's ESM build with
// them; an unexpected delta throws a plain Error.
//
// The MIT License (MIT)
//
// Copyright (c) 2019 Kevin Jahns <kevin.jahns@protonmail.com>.
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

// A function that runs its callback only when it is not already running one.
const createMutex = () => {
  let token = true
  return (f, g) => {
    if (token) {
      token = false
      try {
        f()
      } finally {
        token = true
      }
    } else if (g !== undefined) {
      g()
    }
  }
}

class RelativeSelection {
  constructor(start, end, direction) {
    this.start = start
    this.end = end
    this.direction = direction
  }
}

// The binding class for one Yjs module and one editor namespace.
export function monacoBinding(Y, monaco) {
  const createRelativeSelection = (editor, monacoModel, type) => {
    const sel = editor.getSelection()
    if (sel !== null) {
      const startPos = sel.getStartPosition()
      const endPos = sel.getEndPosition()
      const start = Y.createRelativePositionFromTypeIndex(type, monacoModel.getOffsetAt(startPos))
      const end = Y.createRelativePositionFromTypeIndex(type, monacoModel.getOffsetAt(endPos))
      return new RelativeSelection(start, end, sel.getDirection())
    }
    return null
  }

  const createMonacoSelectionFromRelativeSelection = (editor, type, relSel, doc) => {
    const start = Y.createAbsolutePositionFromRelativePosition(relSel.start, doc)
    const end = Y.createAbsolutePositionFromRelativePosition(relSel.end, doc)
    if (start !== null && end !== null && start.type === type && end.type === type) {
      const model = editor.getModel()
      const startPos = model.getPositionAt(start.index)
      const endPos = model.getPositionAt(end.index)
      return monaco.Selection.createWithDirection(startPos.lineNumber, startPos.column, endPos.lineNumber, endPos.column, relSel.direction)
    }
    return null
  }

  return class MonacoBinding {
    constructor(ytext, monacoModel, editors = new Set(), awareness = null) {
      this.doc = ytext.doc
      this.ytext = ytext
      this.monacoModel = monacoModel
      this.editors = editors
      this.mux = createMutex()
      this._savedSelections = new Map()
      this._beforeTransaction = () => {
        this.mux(() => {
          this._savedSelections = new Map()
          editors.forEach((editor) => {
            if (editor.getModel() === monacoModel) {
              const rsel = createRelativeSelection(editor, monacoModel, ytext)
              if (rsel !== null) {
                this._savedSelections.set(editor, rsel)
              }
            }
          })
        })
      }
      this.doc.on("beforeAllTransactions", this._beforeTransaction)
      this._decorations = new Map()
      this._rerenderDecorations = () => {
        editors.forEach((editor) => {
          if (awareness && editor.getModel() === monacoModel) {
            const currentDecorations = this._decorations.get(editor) || []
            const newDecorations = []
            awareness.getStates().forEach((state, clientID) => {
              if (clientID !== this.doc.clientID && state.selection != null && state.selection.anchor != null && state.selection.head != null) {
                const anchorAbs = Y.createAbsolutePositionFromRelativePosition(state.selection.anchor, this.doc)
                const headAbs = Y.createAbsolutePositionFromRelativePosition(state.selection.head, this.doc)
                if (anchorAbs !== null && headAbs !== null && anchorAbs.type === ytext && headAbs.type === ytext) {
                  let start, end, afterContentClassName, beforeContentClassName
                  if (anchorAbs.index < headAbs.index) {
                    start = monacoModel.getPositionAt(anchorAbs.index)
                    end = monacoModel.getPositionAt(headAbs.index)
                    afterContentClassName = "yRemoteSelectionHead yRemoteSelectionHead-" + clientID
                    beforeContentClassName = null
                  } else {
                    start = monacoModel.getPositionAt(headAbs.index)
                    end = monacoModel.getPositionAt(anchorAbs.index)
                    afterContentClassName = null
                    beforeContentClassName = "yRemoteSelectionHead yRemoteSelectionHead-" + clientID
                  }
                  newDecorations.push({
                    range: new monaco.Range(start.lineNumber, start.column, end.lineNumber, end.column),
                    options: {
                      className: "yRemoteSelection yRemoteSelection-" + clientID,
                      afterContentClassName,
                      beforeContentClassName
                    }
                  })
                }
              }
            })
            this._decorations.set(editor, editor.deltaDecorations(currentDecorations, newDecorations))
          } else {
            this._decorations.delete(editor)
          }
        })
      }
      this._ytextObserver = (event) => {
        this.mux(() => {
          let index = 0
          event.delta.forEach((op) => {
            if (op.retain !== undefined) {
              index += op.retain
            } else if (op.insert !== undefined) {
              const pos = monacoModel.getPositionAt(index)
              const range = new monaco.Selection(pos.lineNumber, pos.column, pos.lineNumber, pos.column)
              const insert = op.insert
              monacoModel.applyEdits([{ range, text: insert }])
              index += insert.length
            } else if (op.delete !== undefined) {
              const pos = monacoModel.getPositionAt(index)
              const endPos = monacoModel.getPositionAt(index + op.delete)
              const range = new monaco.Selection(pos.lineNumber, pos.column, endPos.lineNumber, endPos.column)
              monacoModel.applyEdits([{ range, text: "" }])
            } else {
              throw new Error("Unexpected case")
            }
          })
          this._savedSelections.forEach((rsel, editor) => {
            const sel = createMonacoSelectionFromRelativeSelection(editor, ytext, rsel, this.doc)
            if (sel !== null) {
              editor.setSelection(sel)
            }
          })
        })
        this._rerenderDecorations()
      }
      ytext.observe(this._ytextObserver)
      {
        const ytextValue = ytext.toString()
        if (monacoModel.getValue() !== ytextValue) {
          monacoModel.setValue(ytextValue)
        }
      }
      this._monacoChangeHandler = monacoModel.onDidChangeContent((event) => {
        // apply changes from right to left
        this.mux(() => {
          this.doc.transact(() => {
            event.changes.sort((change1, change2) => change2.rangeOffset - change1.rangeOffset).forEach((change) => {
              ytext.delete(change.rangeOffset, change.rangeLength)
              ytext.insert(change.rangeOffset, change.text)
            })
          }, this)
        })
      })
      this._monacoDisposeHandler = monacoModel.onWillDispose(() => {
        this.destroy()
      })
      if (awareness) {
        editors.forEach((editor) => {
          editor.onDidChangeCursorSelection(() => {
            if (editor.getModel() === monacoModel) {
              const sel = editor.getSelection()
              if (sel === null) {
                return
              }
              let anchor = monacoModel.getOffsetAt(sel.getStartPosition())
              let head = monacoModel.getOffsetAt(sel.getEndPosition())
              if (sel.getDirection() === monaco.SelectionDirection.RTL) {
                const tmp = anchor
                anchor = head
                head = tmp
              }
              awareness.setLocalStateField("selection", {
                anchor: Y.createRelativePositionFromTypeIndex(ytext, anchor),
                head: Y.createRelativePositionFromTypeIndex(ytext, head)
              })
            }
          })
          awareness.on("change", this._rerenderDecorations)
        })
        this.awareness = awareness
      }
    }

    destroy() {
      this._monacoChangeHandler.dispose()
      this._monacoDisposeHandler.dispose()
      this.ytext.unobserve(this._ytextObserver)
      this.doc.off("beforeAllTransactions", this._beforeTransaction)
      if (this.awareness) {
        this.awareness.off("change", this._rerenderDecorations)
      }
    }
  }
}
