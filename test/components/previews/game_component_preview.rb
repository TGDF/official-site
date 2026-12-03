# frozen_string_literal: true

# @display theme front
# @display max_width 405px
# A game card on the indie space and night market pages: its picture, team, video, name and description.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/indie_spaces/index.html.erb, app/views/night_market/index.html.erb
class GameComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A game with a website and a video, so the picture, team and video are links.
  def default
    render(GameComponent.new(game: game(website: "#", video: "#")))
  end

  # A game with no website or video, so the picture, team and video label are plain.
  def without_links
    render(GameComponent.new(game: game))
  end

  private

  def game(**links)
    with_image(Game.new(name: "九日", team: "赤燭", description: "<p>A side-scrolling action game.</p>", **links), :thumbnail)
  end
end
