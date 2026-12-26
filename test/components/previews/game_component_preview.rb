# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# @display max_width 400px
# A game card: its picture under a bar naming it, then its team, video and description.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/indie_spaces/index.html.erb, app/views/night_market/index.html.erb
class GameComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A game with a website and a video, so the picture, team and video are links.
  def default
    render(GameComponent.new(game: game(website: "#", video: "#")))
  end

  # A game with no website or video: the picture is not a link, and the team and video labels are
  # plain text.
  def without_links
    render(GameComponent.new(game: game))
  end

  # A long team name wraps beside the video link, which keeps its line.
  def long_team
    render(GameComponent.new(game: game(team: "獨立遊戲開發者聯合工作室與他們的朋友們", website: "#", video: "#")))
  end

  private

  def game(team: "赤燭", **links)
    with_image(Game.new(name: "九日", team:, description: "<p>A side-scrolling action game.</p>", **links), :thumbnail)
  end
end
