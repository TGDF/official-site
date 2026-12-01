# frozen_string_literal: true

class PartnerItemComponent < ViewComponent::Base
  with_collection_parameter :item

  delegate_missing_to :@item

  def initialize(item:)
    super()
    @item = item
  end

  # A sponsor's description is rich text; a partner still holds the plain text this page
  # has always formatted into paragraphs.
  def description_html
    @item.is_a?(Partner) ? helpers.simple_format(helpers.sanitize(@item.description)) : @item.description
  end
end
