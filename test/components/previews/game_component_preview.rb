# frozen_string_literal: true

# @display theme front
# @display max_width 405px
class GameComponentPreview < ViewComponent::Preview
  include PreviewImages

  def default
    game = with_image(Game.new(name: "九日", team: "赤燭", website: "#", video: "#", description: "<p>A side-scrolling action game.</p>"), :thumbnail)
    render(GameComponent.new(game:))
  end
end
