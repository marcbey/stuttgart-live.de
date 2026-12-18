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

test("mixed direct uploads keep valid files in order without adding their sizes", (t) => {
  const previous = globalThis.DataTransfer
  globalThis.DataTransfer = class {
    files = []
    items = { add: file => this.files.push(file) }
  }
  t.after(() => { globalThis.DataTransfer = previous })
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

test("a combined form upload leaves room for multipart headers and keeps the selected logos", () => {
  const controller = guard()
  const input = { type: "file", files: [{ ...photo, size: limit / 2 }] }
  const event = selection()
  event.target = { elements: [input, { ...input }] }
  controller.submit(event)
  assert.equal(event.prevented, true)
  assert.equal(input.files.length, 1)
  assert.match(controller.messageTarget.textContent, /zusammen/)
  const valid = selection()
  valid.target = { elements: [input, { type: "text" }] }
  controller.submit(valid)
  assert.ok(!valid.prevented)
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
