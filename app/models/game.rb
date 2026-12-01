# frozen_string_literal: true

class Game < ApplicationRecord
  include HasMigratedUpload

  translates :name
  translates :description, backend: Mobility::Backends::ActiveRecord::RichText
  translates :team

  acts_as_tenant :site
  mount_uploader :thumbnail, GameThumbnailUploader
  has_migrated_upload :thumbnail, variants: ImageVariants::GAME_THUMBNAIL, validates_presence: { on: :create }

  validates :name, :description, :team, presence: true

  default_scope -> { order(order: :asc) }
end
