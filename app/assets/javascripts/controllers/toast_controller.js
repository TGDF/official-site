import { Controller } from "@hotwired/stimulus"
import { toast } from "@ui-sdk/web/toast"

// Glue between the page's flash messages and the ui-sdk Toast region. The region stays through
// visits and morphs, which would otherwise drop the toasts it rendered, so a visit brings it in
// after this controller connects; the toasts queue until it renders them. A new page clears the
// toasts of the one before, as its flash replaces theirs. A timed message leaves after ui-sdk's
// default duration, any other stays until dismissed. A toast keeps only its status's icon.
export default class extends Controller {
  static targets = ["region"]
  static values = { messages: Array }

  regionTargetConnected(region) {
    region.renderToast = (item, element) => {
      for (const icon of element.querySelectorAll("[data-toast-type]")) {
        if (icon.dataset.toastType !== item.type) icon.remove()
      }
    }
  }

  connect() {
    toast.dismiss()
    this.show()
    this.connected = true
  }

  disconnect() {
    this.connected = false
  }

  // A morph keeps the controller and brings the next request's messages.
  messagesValueChanged() {
    if (this.connected) this.show()
  }

  show() {
    for (const { type, title, timed } of this.messagesValue) {
      toast({ type, title, duration: timed ? undefined : Infinity })
    }
  }
}
