# frozen_string_literal: true

# A game card: its picture, team, video, name and description. The picture and team link to the game's
# website and the video label to its video; a game without one shows the label as muted text.
class GameComponent < ViewComponent::Base
  include ViewComponent::Translatable

  LABEL = "inline-flex items-baseline gap-2"

  delegate :name, :description, :website, :video, to: :@game

  def initialize(game:)
    super()
    @game = game
  end

  def thumbnail_image
    image = render(Ui::ImageComponent.new(record: @game, field: :thumbnail, variant: :thumb, width: :full,
                                          alt: website.present? ? name : ""))
    return image if website.blank?

    tag.div(class: "flex") do
      render(Ui::LinkComponent.new(href: website, variant: :image, target: "_blank", rel: "noopener", class: "w-full")) { image }
    end
  end

  def link_with_icon(link, label, icon_name)
    return render(Ui::TextComponent.new(class: LABEL)) { label_with_icon(label, icon_name) } if link.blank?

    render(Ui::LinkComponent.new(href: link, target: "_blank", rel: "noopener", class: LABEL)) do
      label_with_icon(label, icon_name)
    end
  end

  private

  def label_with_icon(label, icon_name)
    render(Ui::IconComponent.new(name: icon_name, size: :none)) + label
  end
end
