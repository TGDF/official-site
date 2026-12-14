# frozen_string_literal: true

# A controller serves one section of the year. While the year keeps that section closed (Site#open?),
# its pages answer 404, in HTML and in Markdown alike.
module SiteSection
  extend ActiveSupport::Concern

  class_methods do
    def serves_section(section)
      before_action { not_found unless current_site.open?(section) }
    end
  end
end
