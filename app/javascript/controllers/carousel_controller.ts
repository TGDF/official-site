import { Controller } from "@hotwired/stimulus"
import Swiper from "swiper"
import { Autoplay } from "swiper/modules"
import type { SwiperOptions } from "swiper/types"

export default class CarouselController extends Controller<HTMLElement> {
  static values = { options: Object }
  declare readonly optionsValue: SwiperOptions

  swiper?: Swiper

  connect() {
    this.swiper = new Swiper(this.element, { modules: [Autoplay], ...this.optionsValue })
  }

  disconnect() {
    this.swiper?.destroy()
    this.swiper = undefined
  }
}
