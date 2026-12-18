import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { maxMib: Number }
  static targets = ["notice", "message"]

  // Capture the selection before a field controller changes the preview or creates a blob.
  select(event) {
    const input = event.target
    if (input.type !== "file" || !input.files?.length) return

    const files = Array.from(input.files)
    const rejected = files.filter(file => file.size > this.maxBytes)
    if (!rejected.length) return this.dismiss()

    this.explain(rejected, input.accept?.startsWith("video/"))
    if (rejected.length === files.length) {
      input.value = ""
      event.stopImmediatePropagation()
      return
    }

    const accepted = new DataTransfer()
    for (const file of files) {
      if (file.size <= this.maxBytes) accepted.items.add(file)
    }
    input.files = accepted.files
  }

  accept(event) {
    if (event.file?.size > this.maxBytes) {
      event.preventDefault()
      this.explain([event.file])
    }
  }

  // Direct uploads clear their file inputs. Remaining files share one multipart request.
  submit(event) {
    const inputs = Array.from(event.target.elements).filter(input => input.type === "file" && !input.disabled)
    const bytes = inputs.flatMap(input => Array.from(input.files)).reduce((sum, file) => sum + file.size, 0)
    if (bytes >= this.maxBytes) {
      event.preventDefault()
      event.stopImmediatePropagation()
      this.show(`Die Dateien sind zusammen zu groß. Bitte weniger Dateien auswählen oder die Dateien verkleinern. Das Formular muss unter ${this.maxMibValue} MiB bleiben.`)
    }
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
