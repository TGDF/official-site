# frozen_string_literal: true

# A game card: a figure of its picture and name, then its team, video and description. The figure opens the
# game's website, which the team links to as well. The text below has links of its own, so it stays outside
# the figure and each answers the pointer alone. A game without a website links nowhere but its video, and
# its team is muted text.
class GameComponent < ViewComponent::Base
  include ViewComponent::Translatable
  include LooksHelper

  EXTERNAL = { target: "_blank", rel: "noopener" }.freeze

  delegate :name, :description, :website, :video, to: :@game

  def initialize(game:)
    super()
    @game = game
  end

  # A credit, linked when the game has its address.
  def credit(link, label)
    render(Ui::TextComponent.new(size: :sm)) do
      next label if link.blank?

      render(Ui::LinkComponent.new(href: link, underline: :always, **EXTERNAL)) { label }
    end
  end
end
