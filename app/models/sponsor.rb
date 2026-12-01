# frozen_string_literal: true

class Sponsor < ApplicationRecord
  include HasMigratedUpload

  acts_as_tenant :site

  belongs_to :level, class_name: "SponsorLevel", inverse_of: nil

  translates :name
  translates :description, backend: Mobility::Backends::ActiveRecord::RichText

  mount_uploader :logo, LogoUploader
  has_migrated_upload :logo, variants: ImageVariants::LOGO, validates_presence: true

  validates :name, presence: true

  default_scope -> { order(order: :asc) }
end
