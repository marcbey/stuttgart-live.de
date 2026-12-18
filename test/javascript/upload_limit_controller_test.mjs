import test from "node:test"
import assert from "node:assert/strict"
import { readFile } from "node:fs/promises"

const source = (await readFile(new URL("../../app/javascript/controllers/upload_limit_controller.js", import.meta.url), "utf8"))
  .replace('import { Controller } from "@hotwired/stimulus"', "class Controller {}")
const { default: UploadLimit } = await import(`data:text/javascript;base64,${Buffer.from(source).toString("base64")}`)

const limit = 25 * 1024 ** 2
const photo = { name: "bild.jpg", type: "image/jpeg", size: limit }
const large = { ...photo, name: "poster.jpg", size: limit + 1 }

function guard() {
  return Object.assign(new UploadLimit(), {
    maxMibValue: 25,
    logoTargets: [],
    noticeTarget: { hidden: true },
    messageTarget: { textContent: "" }
  })
}

function selection(...files) {
  return {
    target: { type: "file", value: "ausgewählt", files },
    preventDefault() { this.prevented = true },
    stopImmediatePropagation() { this.stopped = true }
  }
}

test("a direct upload of exactly 25 MiB reaches the uploader unchanged", () => {
  const controller = guard()
  const event = selection(photo)
  controller.select(event)
  assert.ok(!event.stopped)
  assert.equal(event.target.files[0], photo)
  assert.ok(controller.noticeTarget.hidden)
})

test("an oversized replacement stops before preview or upload and can be selected again", () => {
  const controller = guard()
  const event = selection(large)
  controller.select(event)
  assert.equal(event.stopped, true)
  assert.equal(event.target.value, "")
  assert.equal(controller.noticeTarget.hidden, false)
  assert.match(controller.messageTarget.textContent, /poster.jpg.*25 MiB/)
  controller.select(selection(photo))
  assert.ok(controller.noticeTarget.hidden)
})

test("video advice applies before server compression and a poster remains an image", () => {
  const controller = guard()
  controller.select(selection({ ...large, name: "film.mp4", type: "video/mp4" }))
  assert.match(controller.messageTarget.textContent, /Video.*komprimieren/)
  controller.select(selection(large))
  assert.doesNotMatch(controller.messageTarget.textContent, /Video/)
})

function installDataTransfer(t) {
  const previous = globalThis.DataTransfer
  globalThis.DataTransfer = class {
    files = []
    items = { add: file => this.files.push(file) }
  }
  t.after(() => { globalThis.DataTransfer = previous })
}

test("mixed direct uploads keep valid files in order without adding their sizes", (t) => {
  installDataTransfer(t)
  const controller = guard()
  const other = { ...photo, name: "anderes.png" }
  const event = selection(photo, large, other)
  controller.select(event)
  assert.ok(!event.stopped)
  assert.deepEqual(event.target.files, [photo, other])
  assert.match(controller.messageTarget.textContent, /poster.jpg/)
})

test("Trix prevents oversized files before creating an attachment", () => {
  const controller = guard()
  const event = { ...selection(), file: large }
  controller.accept(event)
  assert.equal(event.prevented, true)
  assert.match(controller.messageTarget.textContent, /25 MiB/)
  const valid = { ...selection(), file: photo }
  controller.accept(valid)
  assert.ok(!valid.prevented)
})

test("oversized paste and drop cannot replace the selected text in Trix", () => {
  for (const source of ["clipboardData", "dataTransfer"]) {
    const controller = guard()
    const event = selection()
    event.target = { closest: () => ({ matches: () => false }) }
    event[source] = { files: [large] }
    controller.accept(event)
    assert.equal(event.prevented, true)
    assert.equal(event.stopped, true)
    assert.match(controller.messageTarget.textContent, /poster.jpg/)
  }
})

test("a small PDF cannot make an oversized image selection replace an event description", () => {
  const editor = { matches: selector => selector.includes("description-image-upload") }
  const pdf = { name: "text.pdf", type: "application/pdf", size: 512 }
  const controller = guard()
  for (const source of ["clipboardData", "dataTransfer"]) {
    const event = selection()
    event.target = { closest: () => editor }
    event[source] = { files: [large, pdf] }
    controller.accept(event)
    assert.equal(event.prevented, true)
    assert.doesNotMatch(controller.messageTarget.textContent, /text.pdf/)
  }
})

test("the Trix picker also stops when no eligible image remains", t => {
  installDataTransfer(t)
  const controller = guard()
  const editor = { matches: selector => selector.includes("description-image-upload") }
  const picker = selection(large, { name: "text.pdf", type: "application/pdf", size: 512 })
  controller.element = {}
  Object.assign(picker.target, { hidden: true, parentElement: controller.element, ownerDocument: { activeElement: editor } })
  controller.select(picker)
  assert.equal(picker.stopped, true)
})

test("Trix still handles text and mixed transfers, and other fields keep their paste events", () => {
  for (const files of [[], [large, photo], [photo]]) {
    const event = selection()
    event.target = { closest: () => ({ matches: () => true }) }
    event.clipboardData = { files }
    guard().accept(event)
    assert.ok(!event.prevented)
  }
  const outside = selection()
  outside.target = { closest: () => null }
  outside.clipboardData = { files: [large] }
  guard().accept(outside)
  assert.ok(!outside.prevented)
})

test("a rejected logo replacement keeps the last selection until it is cleared", () => {
  const controller = guard()
  const event = selection({ ...photo, size: 1024 })
  const input = event.target
  const previous = input.files
  controller.logoTargets = [input]
  controller.select(event)
  input.files = [large]
  controller.select(event)
  assert.deepEqual(input.files, previous)
  input.files = []
  controller.select(event)
  input.files = [large]
  controller.select(event)
  assert.equal(input.value, "")
})

test("resetting the form forgets an unsaved logo", () => {
  const controller = guard()
  const form = {}
  const event = selection({ ...photo, size: 1024 })
  event.target.form = form
  controller.logoTargets = [event.target]
  controller.select(event)
  controller.reset({ target: form })
  event.target.files = [large]
  controller.select(event)
  assert.equal(event.target.value, "")
})

test("a combined form upload includes multipart headers and fields and keeps the selected logos", t => {
  const controller = guard()
  const input = { type: "file", files: [{ ...photo, size: limit / 2 }] }
  const event = selection()
  const form = {}
  input.form = form
  controller.logoTargets = [input]
  event.target = form
  // Node's FormData does not have a DOM form constructor.
  const data = new FormData()
  t.mock.method(globalThis, "FormData", function() { return data })
  const logo = new File([new Uint8Array(limit / 2)], "logo.png")
  data.append("logos[]", logo)
  data.append("logos[]", logo)
  controller.submit(event)
  assert.equal(event.prevented, true)
  assert.equal(input.files.length, 1)
  assert.match(controller.messageTarget.textContent, /zusammen/)

  data.delete("logos[]")
  data.append("logo", logo)
  const valid = selection()
  valid.target = form
  controller.submit(valid)
  assert.ok(!valid.prevented)

  for (const [size, description] of [[limit - 1, ""], [limit - 2048, "ä".repeat(1200)]]) {
    const nearLimit = selection()
    nearLimit.target = form
    input.files = [{ ...photo, size }]
    data.set("logo", new File([new Uint8Array(size)], "logo.png"))
    data.set("description", description)
    controller.submit(nearLimit)
    assert.equal(nearLimit.prevented, true)
  }
})

test("the video field advises compression even if the browser reports no MIME type", () => {
  const controller = guard()
  const event = selection({ ...large, name: "film.mov", type: "" })
  event.target.accept = "video/mp4,video/quicktime,video/webm"
  controller.select(event)
  assert.match(controller.messageTarget.textContent, /Video.*komprimieren/)
})

test("multiple oversized selections identify the files and leave the valid selection alone", () => {
  const controller = guard()
  const event = selection(large, { ...large, name: "foto.png" })
  controller.select(event)
  assert.ok(event.stopped)
  assert.match(controller.messageTarget.textContent, /poster.jpg.*foto.png/)
})
