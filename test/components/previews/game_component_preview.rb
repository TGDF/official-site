# frozen_string_literal: true

# @display theme front
# A game card on the indie space and night market pages: its picture, team, video, name and description.
# It is shown in the pages' game grid, three columns from lg and one column below.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/indie_spaces/index.html.erb, app/views/night_market/index.html.erb
class GameComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A game with a website and a video, so the picture, team and video are links.
  def default
    render_in_grid(game(website: "#", video: "#"))
  end

  # A game with no website or video: the picture is not a link, and the team and video labels are
  # muted text.
  def without_links
    render_in_grid(game)
  end

  # A long team name wraps beside the video link, which keeps its line.
  def long_team
    render_in_grid(game(team: "獨立遊戲開發者聯合工作室與他們的朋友們", website: "#", video: "#"))
  end

  # A game in the admin theme, where the primary colour and the type differ.
  # @display theme admin
  def admin
    render_in_grid(game(website: "#", video: "#"))
  end

  private

  def game(team: "赤燭", **links)
    with_image(Game.new(name: "九日", team:, description: "<p>A side-scrolling action game.</p>", **links), :thumbnail)
  end

  def render_in_grid(game)
    render_with_template(template: "game_component_preview/grid", locals: { game: })
  end
end
