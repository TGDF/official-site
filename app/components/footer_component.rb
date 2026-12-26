# frozen_string_literal: true

# Footer: the foot of every front page, on the year's dark plane beside the key visual: the site's logo,
# the pages its header links to, and the copyright line.
class FooterComponent < ViewComponent::Base
  include LooksHelper

  def initialize(current_site:, items: [], slide: nil, **html)
    super()
    @current_site = current_site
    @items = items
    @slide = slide
    @html = html
  end

  private

  attr_reader :current_site

  def links = @items.select { |item| item.fetch(:visible, true) && item[:name].present? && item[:path].present? }

  def copyright = "Copyright © #{Date.current.year} All Rights Reserved. Powered by #{t('site_name')}."
end
