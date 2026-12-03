import { Controller } from "@hotwired/stimulus"

export default class NavbarController extends Controller<HTMLFormElement> {
  static targets = ['collapse', 'button']
  declare readonly collapseTarget: HTMLInputElement
  declare readonly hasCollapseTarget: boolean
  declare readonly buttonTarget: HTMLButtonElement
  declare readonly hasButtonTarget: boolean

  get isCollapsed(): boolean {
    return this.collapseTarget.classList.contains('hidden')
  }

  open() {
    this.collapseTarget.classList.remove('hidden')
    this.expanded = true
  }

  close() {
    this.collapseTarget.classList.add('hidden')
    this.expanded = false
  }

  set expanded(value: boolean) {
    if (this.hasButtonTarget) {
      this.buttonTarget.setAttribute('aria-expanded', String(value))
    }
  }

  toggle(evt) {
    evt.preventDefault()

    if(!this.hasCollapseTarget) {
      return
    }

    if (this.isCollapsed) {
      this.open()
    } else {
      this.close()
    }
  }
}
