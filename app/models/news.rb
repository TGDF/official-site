# frozen_string_literal: true

class News < ApplicationRecord
  extend FriendlyId
  include HasImageAttachment

  acts_as_tenant :site
  belongs_to :author, polymorphic: true

  translates :title
  translates :content, backend: Mobility::Backends::ActiveRecord::RichText
  friendly_id :title, use: :slugged

  self.ignored_columns += %w[thumbnail]
  has_one_image :thumbnail, variants: ImageVariants::NEWS_THUMBNAIL, validates_presence: true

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
