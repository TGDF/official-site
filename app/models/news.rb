# frozen_string_literal: true

class News < ApplicationRecord
  extend FriendlyId
  include HasMigratedUpload

  acts_as_tenant :site
  belongs_to :author, polymorphic: true

  translates :title
  translates :content, backend: Mobility::Backends::ActiveRecord::RichText
  friendly_id :title, use: :slugged

  mount_uploader :thumbnail, ThumbnailUploader
  has_migrated_upload :thumbnail, variants: ImageVariants::NEWS_THUMBNAIL, validates_presence: true

  enum :status, {
    draft: 0,
    published: 1,
    deleted: 2
  }

  validates :title, :content, :slug, presence: true
  validates_uniqueness_to_tenant :slug

  scope :latest, -> { order(created_at: :desc) }

  default_scope -> { where.not(status: :deleted) }
end
