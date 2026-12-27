# frozen_string_literal: true

class Sponsor < ApplicationRecord
  include HasImageAttachment
  include CopiesFromSite

  acts_as_tenant :site

  belongs_to :level, class_name: "SponsorLevel", inverse_of: nil

  translates :name
  translates :description, backend: RichTextBackend

  has_one_image :logo, variants: ImageVariants::LOGO, validates_presence: true

  validates :name, presence: true

  default_scope -> { order(order: :asc) }

  # As the partners page lists them: level by level, each level in its own order.
  scope :by_level, lambda {
    levels = SponsorLevel.arel_table
    joins(:level).reorder(levels[:order], levels[:id], arel_table[:order])
  }
end
