# frozen_string_literal: true

# A game card: its picture under a bar naming it, then its team, video and description. The picture and team link to the game's
# website and the video label to its video; a game without one shows the label as muted text.
class GameComponent < ViewComponent::Base
  include ViewComponent::Translatable
  include LooksHelper

  delegate :name, :description, :website, :video, to: :@game

  def initialize(game:)
    super()
    @game = game
  end

  def thumbnail_image
    image = render(Ui::ImageComponent.new(record: @game, field: :thumbnail, variant: :thumb, width: :full, cut: :md,
                                          alt: website.present? ? name : ""))
    return image if website.blank?

    tag.div(class: "flex") do
      render(Ui::LinkComponent.new(href: website, underline: :none, target: "_blank", rel: "noopener", class: "inline-block w-full")) { image }
    end
  end

  # A team or a video, linked when the game has the address.
  def credit(link, label)
    render(Ui::TextComponent.new(size: :sm)) do
      next label if link.blank?

      render(Ui::LinkComponent.new(href: link, underline: :always, target: "_blank", rel: "noopener")) { label }
    end
  end
end
