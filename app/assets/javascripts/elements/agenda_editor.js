import { definePrimitive, createTransfer, createReorder, createResize, live } from "@ui-sdk/core"
import { createParts } from "@ui-sdk/web"

// The key a slot being drawn on empty space goes by until its form saves it.
const NEW = "new"
// The length a session dropped on a room starts with; its form can change it.
const SESSION_MINUTES = 30

// One day of the agenda as the admin edits it, built on ui-sdk behaviors:
//
// - createTransfer moves a session between the unscheduled ones, a slot's hold and a room's lane;
// - createReorder moves a room's name to another column;
// - createResize moves a slot, pulls its edges, and draws a new one on empty space.
//
// The editor keeps no record of its own: the server's markup holds every list, order and place,
// and each change goes out as an event (sessionmove, slotchange, slotdraw, roommove) for the page
// to save. A save sends new markup, and the editor reads its state back from it, as a <select>
// follows its options.
const agenda = definePrimitive({
  name: "agenda",
  options: {
    scale: "number", firstMinute: "number", lastMinute: "number", step: "number",
    onSessionMove: "callback", onSlotChange: "callback", onSlotDraw: "callback", onRoomMove: "callback"
  },
  live: ["resizing", "hovered", "unscheduling"],
  state: () => ({ lists: {}, carrying: null, rooms: [], reordering: null, resizing: null, hovered: null, unscheduling: false }),
  api: (context) => {
    const { store } = context
    const grid = new Grid(context)
    const unit = () => grid.minutes(context.options().scale)
    // A drag ends with a click on what was pressed; the click opens a form only when nothing moved.
    let dragged = false
    // A carried session goes to the nearest list, and of two under the pointer to the one joined
    // first; lanes join last on every press, so a slot's hold wins over the lane beneath it.
    const lanes = new Map()
    const bindLane = (el, list) => {
      lanes.set(list, { el, release: api.transfer.bindList(el, list) })
      return () => { lanes.get(list)?.release(); lanes.delete(list) }
    }

    // The slot the last drag held, and whether its drop went to the unscheduled ones instead.
    let released = null
    let keep = false
    const sessionOf = (slot) => grid.element?.querySelector(`[data-slot=agenda-slot][value="${slot}"]`)?.getAttribute("session")
    const overTray = (event) => {
      const tray = grid.element?.closest("agenda-editor")?.querySelector("agenda-tray")?.getBoundingClientRect()
      return !!tray && event instanceof PointerEvent &&
        event.clientX >= tray.left && event.clientX <= tray.right && event.clientY >= tray.top && event.clientY <= tray.bottom
    }

    const api = {
      grid,
      dragged: () => dragged,
      press: () => { dragged = false },
      bindLane,
      carry: (event, session) => {
        lanes.forEach((lane, list) => { lane.release(); lane.release = api.transfer.bindList(lane.el, list) })
        api.transfer.pointerdown(event, session)
      },

      transfer: createTransfer(context, {
        key: "lists",
        draft: "carrying",
        // Left and Right pass the unscheduled ones, then each slot in time order, then the rooms.
        order: () => Object.keys(store.get().lists).sort((a, b) => a.startsWith("lane:") - b.startsWith("lane:")),
        label: (session) => grid.element?.querySelector(`[data-slot=agenda-session][value="${session}"]`)?.textContent.trim(),
        listLabel: (list) => grid.element?.querySelector(`[data-list="${list}"]`)?.getAttribute("aria-label"),
        set: (_lists, { key, from, to, event }) => {
          if (from !== to) {
            dragged = true
            context.options().onSessionMove?.(to, { session: key, from, at: grid.placementAt(event, to, unit()) })
          }
          return false
        }
      }),

      reorder: createReorder(context, {
        slot: "room",
        key: "rooms",
        draft: "reordering",
        orientation: () => "horizontal",
        label: (room) => grid.element?.querySelector(`[data-slot=agenda-room][value="${room}"]`)?.textContent.trim(),
        set: (order) => {
          const room = moved(store.get().rooms, order)
          if (room) {
            dragged = true
            context.options().onRoomMove?.(order.indexOf(room), { room })
          }
          return false
        }
      }),

      resize: createResize(context, {
        boxes: () => grid.boxes(),
        draft: "resizing",
        min: () => ({ width: grid.laneWidth, height: grid.rowHeight }),
        bounds: () => grid.bounds(),
        snap: (box, { key, handle }) => grid.snap(box, key === NEW ? "draw" : handle, unit()),
        // A slot is named by its link, its time and heading, not by the speakers and tags below it.
        label: (slot) => grid.element?.querySelector(`[data-slot=agenda-slot][value="${slot}"] a`)?.textContent.replace(/\s+/g, " ").trim(),
        // A slot moved over the unscheduled ones gives its session back there, and an empty one
        // changes nothing; either way the slot stays where it was.
        onDraftChange: (draft, { event }) => {
          if (draft) {
            dragged = true
            released = draft.key
            store.set({ unscheduling: draft.handle === "move" && !!sessionOf(draft.key) && overTray(event) })
            return
          }
          const { unscheduling } = store.get()
          store.set({ unscheduling: false })
          if (event?.type !== "pointerup" || !overTray(event)) return
          keep = true
          if (unscheduling) context.options().onSessionMove?.("tray", { session: sessionOf(released), from: `slot:${released}` })
        },
        set: (boxes) => {
          if (keep) {
            keep = false
            return false
          }
          const drawn = boxes[NEW]
          if (drawn) {
            context.options().onSlotDraw?.(grid.placementOf(drawn), {})
            return false
          }
          const before = grid.boxes()
          const slot = Object.keys(boxes).find((key) => !sameBox(boxes[key], before[key]))
          if (slot) context.options().onSlotChange?.(grid.placementOf(boxes[slot]), { slot })
          return false
        }
      }),

      // Arrows move the focused slot a room or a scale step; Shift with an arrow moves its end.
      slotKeydown(event, slot) {
        if (event.altKey || event.metaKey || event.ctrlKey) return false
        const across = { ArrowLeft: -1, ArrowRight: 1 }[event.key]
        const along = { ArrowUp: -1, ArrowDown: 1 }[event.key]
        if (!across && !along) return false

        event.preventDefault()
        const handle = event.shiftKey ? (across ? "e" : "s") : "move"
        return api.resize.resizeBy(slot, handle, (across ?? 0) * grid.laneWidth, (along ?? 0) * unit() * grid.rowHeight,
          { reason: "resize-key", event })
      },

      // A click on empty space opens a new slot's form for one scale step there.
      laneClick(event, lane) {
        if (dragged) return
        const minute = grid.minuteAt(event.clientY, unit())
        context.options().onSlotDraw?.({ lane, span: 1, startsAt: minute, endsAt: minute + context.options().scale }, {})
      }
    }
    return api
  },
  slots: (slot) => ({
    root: slot({
      on: { pointerdown: (_event, { api }) => api.press() },
      bind: (el, part) => {
        part.api.grid.element = el
        // New markup from the server, through a Turbo morph or a stream, holds the saved state.
        const read = () => {
          const { lists, rooms, carrying, reordering, resizing } = part.store.get()
          if (carrying || reordering || resizing) return
          const saved = { lists: readLists(el), rooms: readRooms(el) }
          if (JSON.stringify(saved) !== JSON.stringify({ lists, rooms })) part.store.set(saved)
        }
        read()
        const observer = new MutationObserver(read)
        observer.observe(el, { childList: true, subtree: true })
        const place = () => {
          placeSessions(el, part.api.transfer.lists(part.store.get()))
          placeRooms(el, part.api.reorder.order(part.store.get()))
          writeHint(el, part)
        }
        const stop = part.store.subscribe(place)
        place()
        return () => { observer.disconnect(); stop() }
      }
    }),

    // The unscheduled sessions, and where a slot dragged over them gives back its session.
    tray: slot({
      attrs: () => ({ role: "listbox" }),
      live: live((state) => ({ "data-active": state.unscheduling ? "" : undefined })),
      bind: (el, { api }) => api.transfer.bindList(el, "tray")
    }),

    // An empty slot's place for a session.
    hold: slot({
      props: { value: "string" },
      attrs: () => ({ role: "listbox" }),
      bind: (el, { api, key }) => api.transfer.bindList(el, `slot:${key}`)
    }),

    session: slot({
      props: { value: "string" },
      attrs: (state, { api, key }) => ({
        role: "option",
        tabindex: "0",
        "aria-selected": String(api.transfer.moving(state, key)),
        "data-dragging": api.transfer.dragging(state, key) ? "" : undefined
      }),
      on: {
        keydown: (event, { api, key }) => api.transfer.keydown(event, key),
        pointerdown: (event, { api, key }) => api.carry(event, key)
      },
      bind: (el, { api, key }) => api.transfer.bindItem(el, key)
    }),

    // A room's column: where a session lands for a new slot, and where a new slot is drawn.
    lane: slot({
      props: { value: "string" },
      attrs: () => ({ role: "listbox" }),
      on: {
        pointerdown: (event, { el, api }) => {
          if (event.target !== el) return
          const at = api.grid.point(event)
          api.resize.surfacePointerdown(event, NEW, at, api.grid.element)
        },
        pointermove: (event, { el, store, api, key }) => {
          if (event.pointerType !== "mouse" || event.target !== el || store.get().resizing) return
          store.set({ hovered: { lane: api.grid.laneIndex(key), minute: api.grid.minuteAt(event.clientY, api.grid.minutes(api.grid.scale)) } })
        },
        pointerleave: (_event, { store }) => store.set({ hovered: null }),
        click: (event, { el, api, key }) => { if (event.target === el) api.laneClick(event, api.grid.laneIndex(key)) }
      },
      bind: (el, { api, key }) => api.bindLane(el, `lane:${key}`)
    }),

    rooms: slot({ attrs: () => ({ role: "listbox", "aria-orientation": "horizontal" }) }),

    room: slot({
      props: { value: "string" },
      attrs: (state, { api, key }) => ({
        role: "option",
        tabindex: "0",
        "aria-roledescription": "sortable item",
        "aria-selected": String(api.reorder.moving(state, key)),
        "data-dragging": api.reorder.dragging(state, key) ? "" : undefined
      }),
      on: {
        keydown: (event, { api, key }) => api.reorder.keydown(event, key),
        pointerdown: (event, { api, key }) => api.reorder.pointerdown(event, key)
      },
      bind: (el, part) => part.api.reorder.bind(el, part)
    }),

    // A slot's box: pressed, it moves; its link opens the form unless a drag just ended. Its grid
    // area comes from its place, and while it is dragged, from the box the drag gives it.
    slot: slot({
      props: { value: "string", lane: "number", span: "number", startsAt: "number", endsAt: "number" },
      live: live((state, { api, key, props }) => ({
        "data-resizing": api.resize.dragging(state, key) ? "" : undefined,
        style: api.resize.style(state, key) ?? api.grid.area(props)
      })),
      on: {
        pointerdown: (event, { el, api, key }) => api.resize.pointerdown(event, key, "move", el),
        keydown: (event, { api, key }) => api.slotKeydown(event, key),
        click: (event, { api }) => { if (api.dragged()) event.preventDefault() }
      }
    }),

    // An edge of a slot, keyed `<slot>:<handle>`: the start or end room (w, e), or the end time (s).
    // It shows only its cursor.
    edge: slot({
      props: { value: "string" },
      attrs: (_state, { api, key }) => api.resize.handleAttrs(key.split(":")[1]),
      on: {
        pointerdown: (event, { el, api, key }) => {
          const [slot, handle] = key.split(":")
          api.resize.pointerdown(event, slot, handle, el)
        }
      }
    }),

    // Where a new slot would go: under the mouse, or as it is drawn.
    hint: slot({
      live: live((state, { api }) => {
        const drawn = state.resizing?.key === NEW ? api.grid.placementOf(state.resizing.box) : null
        const place = drawn ?? (state.hovered && !state.resizing ? api.grid.hovered(state.hovered) : null)
        return { hidden: place ? undefined : "", "data-drawing": drawn ? "" : undefined, style: place ? api.grid.area(place) : undefined }
      })
    })
  })
})

// Measures the grid in pixels, the units of the slot boxes, and turns boxes into places on the
// agenda: a lane, a span of lanes, and minutes from midnight.
class Grid {
  constructor(context) {
    this.context = context
    this.element = null
  }

  get options() { return this.context.options() }
  get scale() { return this.options.scale }
  get lanes() { return [...this.element.querySelectorAll("[data-slot=agenda-lane]")] }
  get origin() { return this.element.querySelector("[data-grid]").getBoundingClientRect() }

  get frame() {
    const origin = this.origin
    const [first, last] = [this.lanes[0], this.lanes.at(-1)].map((lane) => lane.getBoundingClientRect())
    return { left: first.left - origin.left, top: first.top - origin.top, right: last.right - origin.left, bottom: first.bottom - origin.top }
  }

  get laneWidth() { return this.lanes[0].getBoundingClientRect().width }
  get rowHeight() { return (this.frame.bottom - this.frame.top) / ((this.options.lastMinute - this.options.firstMinute) / this.options.step) }

  // Steps of `minutes` as rows.
  minutes(minutes) { return minutes / this.options.step }

  bounds() { return this.frame }

  point(event) {
    const origin = this.origin
    return { x: event.clientX - origin.left, y: event.clientY - origin.top }
  }

  laneIndex(room) { return this.lanes.findIndex((lane) => lane.getAttribute("value") === room) }

  // The minute under a pointer, down to the start of its scale step.
  minuteAt(clientY, rows) {
    const { top } = this.frame
    const row = Math.floor((clientY - this.origin.top - top) / this.rowHeight / rows) * rows
    return clamp(this.options.firstMinute + row * this.options.step, this.options.firstMinute, this.options.lastMinute - rows * this.options.step)
  }

  // Where a session dropped in a list goes: a lane takes the pointer's place, or the day's start
  // from the keyboard, for its new slot's form.
  placementAt(event, list, rows) {
    if (!list.startsWith("lane:")) return null
    const minute = event instanceof PointerEvent ? this.minuteAt(event.clientY, rows) : this.options.firstMinute
    return { lane: this.laneIndex(list.slice(5)), span: 1, startsAt: minute, endsAt: Math.min(minute + SESSION_MINUTES, this.options.lastMinute) }
  }

  boxes() {
    return Object.fromEntries([...this.element.querySelectorAll("agenda-slot")].map((slot) => {
      const [lane, span, startsAt, endsAt] = ["lane", "span", "starts-at", "ends-at"].map((name) => Number(slot.getAttribute(name)))
      return [slot.getAttribute("value"), this.boxOf({ lane, span, startsAt, endsAt })]
    }))
  }

  boxOf({ lane, span, startsAt, endsAt }) {
    const { left, top } = this.frame
    const row = (minute) => top + this.minutes(minute - this.options.firstMinute) * this.rowHeight
    return { x: left + lane * this.laneWidth, y: row(startsAt), width: span * this.laneWidth, height: row(endsAt) - row(startsAt) }
  }

  placementOf({ x, y, width, height }) {
    const { left, top } = this.frame
    const minute = (at) => this.options.firstMinute + Math.round((at - top) / this.rowHeight) * this.options.step
    const lane = Math.round((x - left) / this.laneWidth)
    return { lane, span: Math.max(1, Math.round(width / this.laneWidth)), startsAt: minute(y), endsAt: minute(y + height) }
  }

  // Lines a box up with the lanes and the scale. A move keeps the box's size; a handle snaps only
  // the edges it pulls, so a slot starting off the scale keeps its start while its end moves.
  snap(box, handle, rows) {
    const { left, top, right, bottom } = this.frame
    const across = (at, round = Math.round) => left + clamp(round((at - left) / this.laneWidth), 0, this.lanes.length) * this.laneWidth
    const step = rows * this.rowHeight
    const along = (at, round = Math.round) => top + clamp(round((at - top) / step) * step, 0, bottom - top)
    let [x1, y1, x2, y2] = [box.x, box.y, box.x + box.width, box.y + box.height]
    if (handle === "move") {
      x1 = clamp(across(x1), left, right - box.width)
      y1 = clamp(along(y1), top, bottom - box.height)
      return { ...box, x: x1, y: y1 }
    }
    const draw = handle === "draw"
    // A side edge, and a drawn box, take in every lane the pointer has reached.
    if (draw || handle.includes("w")) x1 = Math.min(across(x1, Math.floor), x2 - this.laneWidth)
    if (draw || handle.includes("e")) x2 = Math.max(across(x2, Math.ceil), x1 + this.laneWidth)
    if (draw || handle.includes("n")) y1 = draw ? along(y1, Math.floor) : Math.min(along(y1), y2 - this.rowHeight)
    if (draw || handle.includes("s")) y2 = draw ? Math.max(along(y2, Math.ceil), y1 + step) : Math.max(along(y2), y1 + this.rowHeight)
    return { x: x1, y: y1, width: x2 - x1, height: y2 - y1 }
  }

  hovered({ lane, minute }) {
    return { lane, span: 1, startsAt: minute, endsAt: minute + this.scale }
  }

  // A place as the custom properties its element reads for its grid area.
  area({ lane, span, startsAt, endsAt }) {
    const row = (minute) => this.minutes(minute - this.options.firstMinute) + 2
    return `--row: ${row(startsAt)} / ${row(Math.min(endsAt, this.options.lastMinute))}; --column: ${lane + 2} / ${lane + 2 + span}`
  }
}

const readLists = (el) => Object.fromEntries([...el.querySelectorAll("[data-list]")].map((list) =>
  [list.dataset.list, [...list.querySelectorAll(":scope > [data-slot=agenda-session], :scope > agenda-session")].map((item) => item.getAttribute("value"))]))

const readRooms = (el) => [...el.querySelectorAll("agenda-room")].map((room) => room.getAttribute("value"))

// Puts each session element in the list the state names, moving only those out of place so a
// focused one keeps its focus.
function placeSessions(el, lists) {
  for (const [name, keys] of Object.entries(lists)) {
    const list = el.querySelector(`[data-list="${name}"]`)
    if (!list) continue
    let before = list.querySelector(":scope > agenda-session")
    for (const key of keys) {
      const item = el.querySelector(`agenda-session[value="${key}"]`)
      if (!item) continue
      if (item !== before) {
        const focused = item.contains(document.activeElement)
        list.insertBefore(item, before)
        if (focused) item.focus()
      }
      before = item.nextElementSibling
    }
  }
}

// Gives each room's heading the column the order puts its name in.
function placeRooms(el, order) {
  order.forEach((room, index) => el.querySelector(`agenda-room[value="${room}"]`)?.closest("[data-room-column]")?.style.setProperty("--column", index + 2))
}

// Writes the time a new slot would take into the hint's text.
function writeHint(el, part) {
  const hint = el.querySelector("agenda-hint > *")
  const { resizing, hovered } = part.store.get()
  const place = resizing?.key === NEW ? part.api.grid.placementOf(resizing.box) : hovered && part.api.grid.hovered(hovered)
  const text = place && (resizing ? `${clock(place.startsAt)} – ${clock(place.endsAt)}` : clock(place.startsAt))
  if (hint && text && hint.textContent !== text) hint.textContent = text
}

// The key that moved between two orders of the same keys.
function moved(before, after) {
  return before.find((key) => {
    const rest = (order) => order.filter((other) => other !== key).join()
    return rest(before) === rest(after) && before.indexOf(key) !== after.indexOf(key)
  })
}

const sameBox = (a, b) => a && b && ["x", "y", "width", "height"].every((side) => Math.abs(a[side] - b[side]) < 0.5)

const clamp = (value, min, max) => Math.min(Math.max(value, min), max)

export function clock(minute) {
  return [Math.floor(minute / 60), minute % 60].map((part) => String(part).padStart(2, "0")).join(":")
}

createParts(agenda, {
  root: { tag: "agenda-editor", display: "block" },
  tray: { tag: "agenda-tray", display: "block" },
  hold: { tag: "agenda-hold", display: "block" },
  session: { tag: "agenda-session", display: "block" },
  lane: { tag: "agenda-lane", display: "block" },
  rooms: { tag: "agenda-rooms", display: "contents" },
  room: { tag: "agenda-room", display: "block" },
  slot: { tag: "agenda-slot", display: "block" },
  edge: { tag: "agenda-edge", display: "block" },
  hint: { tag: "agenda-hint", display: "block" }
})
