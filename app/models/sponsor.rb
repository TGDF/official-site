# frozen_string_literal: true

class Sponsor < ApplicationRecord
  include HasImageAttachment

  acts_as_tenant :site

  belongs_to :level, class_name: "SponsorLevel", inverse_of: nil

  translates :name
  translates :description, backend: Mobility::Backends::ActiveRecord::RichText

  self.ignored_columns += %w[logo]
  has_one_image :logo, variants: ImageVariants::LOGO, validates_presence: true

  validates :name, presence: true

  default_scope -> { order(order: :asc) }
end
