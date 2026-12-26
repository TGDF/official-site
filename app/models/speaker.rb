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

  # A speaker's page: their description and each of their sessions in detail.
  scope :with_session_details, -> { includes(:rich_text_translations, sessions: Session::DETAILS).strict_loading }

  # The admin's list: each speaker with their picture and when their sessions run.
  scope :with_schedule, -> { with_attached_avatar.includes(sessions: { slot: :day }).strict_loading }

  validates :name, :slug, :description, presence: true
  validates_uniqueness_to_tenant :slug

  # Their sessions in the order they run, those without a slot last.
  def schedule = sessions.partition(&:slot).flat_map { it.sort_by(&:schedule_order) }

  # FriendlyId clears the slug on dup; a copy keeps it so a clash with this year's
  # speakers fails instead of minting a new one.
  def copy(**attributes)
    super(slug:, **attributes)
  end
end
