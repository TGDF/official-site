# frozen_string_literal: true

# A game card: its picture under a bar naming it, then its team, video and description. Its name's link
# covers the picture and the bar and opens the game's website, which the team links to as well. The text
# below has links of its own, so it stays outside that link and each answers the pointer alone. A game
# without a website links nowhere but its video, and its team is muted text.
class GameComponent < ViewComponent::Base
  include ViewComponent::Translatable
  include LooksHelper

  delegate :name, :description, :website, :video, to: :@game

  def initialize(game:)
    super()
    @game = game
  end

  # The game's name, whose link covers the picture when the game has a website.
  def title
    return name if website.blank?

    render(Ui::LinkComponent.new(href: website, underline: :none, tone: :monochrome, stretched: true, target: "_blank", rel: "noopener", class: look(:game, :link))) { name }
  end

  # A credit, linked when the game has its address.
  def credit(link, label)
    render(Ui::TextComponent.new(size: :sm)) do
      next label if link.blank?

      render(Ui::LinkComponent.new(href: link, underline: :always, target: "_blank", rel: "noopener")) { label }
    end
  end
end
