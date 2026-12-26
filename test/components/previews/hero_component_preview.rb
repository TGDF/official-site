# frozen_string_literal: true

require_relative "preview_images"

# @logical_path organisms
# @display theme front
# The head of a front page: the year's dark plane with the trail and the title, over a faint English
# word, beside the key visual.
#
# - Level: Organism
# - Kind: Domain
# - Used in: Templates::LandingComponent, Templates::ArticleComponent, Templates::ProfileComponent
class HeroComponentPreview < ViewComponent::Preview
  include PreviewImages

  Crumb = Struct.new(:text, :url, :current?)

  # A page that its Hero titles.
  # @param title text
  def lg(title: "議程表")
    render(HeroComponent.new(title:, word: "Agenda", breadcrumbs: trail(title), slide:))
  end

  # A page whose own picture and title rest over it, such as a news article.
  def sm
    render(HeroComponent.new(breadcrumbs: trail("新聞", current: false), slide:))
  end

  # A page with slides of its own, shown whole under its title's panel.
  def with_slides
    render(HeroComponent.new(title: "獨立遊戲空間", breadcrumbs: trail("獨立遊戲空間"), sliders: [ slide, slide ]))
  end

  # A year without slides.
  def without_slide
    render(HeroComponent.new(title: "議程表", word: "Agenda", breadcrumbs: trail("議程表")))
  end

  private

  def slide = with_image(Slider.new, :image)

  def trail(name, current: true) = [ Crumb.new("首頁", "#", false), Crumb.new(name, "#", current) ]
end
