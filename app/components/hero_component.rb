# frozen_string_literal: true

# Hero: the head of every front page but the home page, whose Slider takes its place. The year's dark
# plane holds the trail to the page and its title as the h1, over a faint English word, beside the key
# visual. Without a title it is lower, for a page such as a news article whose own picture and title
# rest over it.
class HeroComponent < ViewComponent::Base
  include LooksHelper

  def initialize(title: nil, word: nil, breadcrumbs: nil, slide: nil, variant: :large)
    super()
    @title = title
    @word = word
    @breadcrumbs = breadcrumbs
    @slide = slide
    @variant = variant
  end

  private

  def size = @title ? :lg : :sm
end
