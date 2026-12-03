# frozen_string_literal: true

# @display theme front
# @display max_width 405px
class GameComponentPreview < ViewComponent::Preview
  def default
    game = with_image(Game.new(name: "九日", team: "赤燭", website: "#", video: "#", description: "<p>A side-scrolling action game.</p>"), :thumbnail)
    render(GameComponent.new(game:))
  end

  private

  # The record is never saved, so its image is a placeholder the size of the thumb variant
  # (640x360), shown in one column of the indie space grid.
  PLACEHOLDER = "data:image/svg+xml,#{ERB::Util.url_encode('<svg xmlns="http://www.w3.org/2000/svg" width="640" height="360"><rect width="100%" height="100%" fill="#d1d5db"/></svg>')}".freeze

  def with_image(record, field)
    record.tap { |r| r.define_singleton_method(:"#{field}_url") { |*| PLACEHOLDER } }
  end
end
