# frozen_string_literal: true

class Speaker < ApplicationRecord
  extend FriendlyId
  include HasImageAttachment
  include CopiesFromSite

  acts_as_tenant :site
  translates :name, :title
  translates :description, backend: RichTextBackend
  friendly_id :name, use: :slugged

  has_one_image :avatar, variants: ImageVariants::AVATAR, validates_presence: true

  has_many :session_speakers, dependent: :destroy
  has_many :sessions, through: :session_speakers

  default_scope -> { order(order: :asc, created_at: :asc) }

  validates :name, :slug, :description, presence: true
  validates_uniqueness_to_tenant :slug

  # FriendlyId clears the slug on dup; a copy keeps it so a clash with this year's
  # speakers fails instead of minting a new one.
  def copy(**attributes)
    super(slug:, **attributes)
  end
end
