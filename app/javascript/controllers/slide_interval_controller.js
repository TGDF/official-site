import { Controller } from "@hotwired/stimulus"

// Slide interval: each slide of a ui-sdk Carousel shows for its own time. On the carousel's
// pagechange it sets the carousel's interval from the slide coming in, so rotation waits that long
// on it (docs/design-system.md#glue-controllers).
export default class SlideIntervalController extends Controller {
  static targets = ["slide"]

  follow(event) {
    const slide = this.slideTargets[event.detail.value - 1]
    if (slide) this.element.interval = Number(slide.dataset.interval)
  }
}
