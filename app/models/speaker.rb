# frozen_string_literal: true

class Speaker < ApplicationRecord
  extend FriendlyId
  include HasMigratedUpload

  acts_as_tenant :site
  translates :name, :title
  translates :description, backend: Mobility::Backends::ActiveRecord::RichText
  friendly_id :name, use: :slugged

  mount_uploader :avatar, AvatarUploader
  has_migrated_upload :avatar, variants: ImageVariants::AVATAR, validates_presence: true

  has_many :agendas_speakers, dependent: :destroy
  has_many :agendas, through: :agendas_speakers

  default_scope -> { order(order: :asc) }

  validates :name, :slug, :description, presence: true
  validates_uniqueness_to_tenant :slug
end
