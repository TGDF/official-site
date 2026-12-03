# frozen_string_literal: true

# @display theme front
class GameComponentPreview < ViewComponent::Preview
  def default
    game = with_image(Game.new(name: "九日", team: "赤燭", website: "#", video: "#", description: "<p>A side-scrolling action game.</p>"), :thumbnail)
    render(GameComponent.new(game:))
  end

  private

  # The record is never saved, so its image is a bundled asset instead of an upload.
  def with_image(record, field)
    record.tap { |r| r.define_singleton_method(:"#{field}_url") { |*| "logo.png" } }
  end
end
