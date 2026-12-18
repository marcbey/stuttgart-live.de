import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { maxMib: Number }
  static targets = ["notice", "message", "logo"]
  previousLogos = new WeakMap()

  // Capture the selection before a field controller changes the preview or creates a blob.
  select(event) {
    const input = event.target
    if (input.type !== "file") return
    if (!input.files?.length) {
      this.previousLogos.delete(input)
      return
    }

    const files = Array.from(input.files)
    const rejected = files.filter(file => file.size > this.maxBytes)
    // Trix appends its hidden picker to the body while the editor keeps focus.
    const editor = input.hidden && input.parentElement === this.element ? input.ownerDocument.activeElement : null
    if (rejected.length && !this.hasUsableFile(files, editor)) {
      this.explain(rejected, input.accept?.startsWith("video/"))
      if (this.previousLogos.has(input)) input.files = this.previousLogos.get(input)
      else input.value = ""
      event.stopImmediatePropagation()
      return
    }

    if (rejected.length) {
      this.explain(rejected)
      const accepted = new DataTransfer()
      for (const file of files) {
        if (file.size <= this.maxBytes) accepted.items.add(file)
      }
      input.files = accepted.files
    } else {
      this.dismiss()
    }

    // Unlike direct uploads, logos exist only in the file input until submit.
    if (this.logoTargets.includes(input)) this.previousLogos.set(input, input.files)
  }

  reset(event) {
    for (const input of this.logoTargets) {
      if (input.form === event.target) this.previousLogos.delete(input)
    }
  }

  accept(event) {
    // Trix replaces selected text even when it rejects every attachment.
    // Stop those transfers early. For mixed transfers Trix checks each file separately.
    const editor = event.file ? null : event.target.closest("trix-editor")
    if (!event.file && !editor) return
    const files = event.file ? [event.file] : Array.from((event.clipboardData || event.dataTransfer)?.files || [])
    const rejected = files.filter(file => file.size > this.maxBytes)
    if (!rejected.length || this.hasUsableFile(files, editor)) return

    event.preventDefault()
    if (!event.file) event.stopImmediatePropagation()
    this.explain(rejected)
  }

  hasUsableFile(files, editor) {
    const imagesOnly = editor?.matches('trix-editor[data-controller~="description-image-upload"]')
    return files.some(file => file.size <= this.maxBytes && (!imagesOnly || file.type.startsWith("image/")))
  }

  submit(event) {
    const form = event.target
    if (!this.logoTargets.some(input => input.form === form && !input.disabled && input.files.length)) return

    if (this.multipartBytes(new FormData(form, event.submitter)) > this.maxBytes) {
      event.preventDefault()
      event.stopImmediatePropagation()
      this.show(`Logos und Formulardaten sind zusammen zu groß. Bitte weniger oder kleinere Dateien auswählen, damit das Formular unter ${this.maxMibValue} MiB bleibt.`)
    }
  }

  multipartBytes(data) {
    const encoder = new TextEncoder()
    let bytes = 0
    for (const [name, value] of data) {
      // Allow for browser-generated multipart headers and boundaries without reading file contents.
      bytes += 256 + encoder.encode(name).length
      if (typeof value === "string") {
        bytes += encoder.encode(value.replace(/\r\n?|\n/g, "\r\n")).length
      } else {
        bytes += value.size + encoder.encode((value.webkitRelativePath || value.name) + value.type).length
      }
    }
    return bytes
  }

  get maxBytes() {
    return this.maxMibValue * 1024 ** 2
  }

  explain(files, videoField = false) {
    const names = files.slice(0, 2).map(file => `„${file.name}“`).join(", ")
    const more = files.length > 2 ? ` und ${files.length - 2} weitere` : ""
    const label = files.length === 1 ? `${names} ist zu groß.` : `${names}${more} sind zu groß.`
    const video = videoField || files.some(file => file.type.startsWith("video/"))
    const advice = video ? "Bitte das Video vor dem Hochladen komprimieren." : "Bitte die Bildgröße reduzieren."
    this.show(`${label} Maximal ${this.maxMibValue} MiB pro Datei. ${advice}`)
  }

  show(message) {
    this.noticeTarget.hidden = false
    this.messageTarget.textContent = message
  }

  dismiss() {
    this.noticeTarget.hidden = true
    this.messageTarget.textContent = ""
  }
}
