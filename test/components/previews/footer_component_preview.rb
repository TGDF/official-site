# frozen_string_literal: true

require_relative "preview_images"

# @logical_path organisms
# @display theme front
# The foot of every front page: the logo, the pages and the copyright line beside the key visual.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/layouts/application.html.erb
class FooterComponentPreview < ViewComponent::Preview
  include PreviewImages

  # The pages an opened site lists, and the year's key visual.
  def default
    items = %w[首頁 新聞 講者 議程表 合作夥伴 活動守則].map { { name: it, path: "#" } }
    render(FooterComponent.new(current_site: Site.new(name: "TGDF"), items:, slide: with_image(Slider.new, :image)))
  end
end
