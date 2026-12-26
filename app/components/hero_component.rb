# frozen_string_literal: true

# Hero: the head of every front page; on the home page its Slider takes its place once the year has slides. The year's dark
# plane holds the trail to the page and its title as the h1, over a faint English word, beside the key
# visual. Without a title it is lower, for a page such as a news article whose own picture and title
# rest over it. A page with slides of its own, such as the indie space, shows them whole in place of the
# plane, with the trail and the title on a Callout over their foot.
class HeroComponent < ViewComponent::Base
  include LooksHelper

  def initialize(title: nil, word: nil, breadcrumbs: nil, slide: nil, sliders: [], variant: :large)
    super()
    @title = title
    @word = word
    @breadcrumbs = breadcrumbs
    @slide = slide
    @sliders = sliders.to_a
    @variant = variant
  end

  private

  def slides? = @sliders.any?

  def size = @title ? :lg : :sm
end
