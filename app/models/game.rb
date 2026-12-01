# frozen_string_literal: true

class Game < ApplicationRecord
  include HasImageAttachment

  translates :name
  translates :description, backend: Mobility::Backends::ActiveRecord::RichText
  translates :team

  acts_as_tenant :site
  self.ignored_columns += %w[thumbnail]
  has_one_image :thumbnail, variants: ImageVariants::GAME_THUMBNAIL, validates_presence: { on: :create }

  validates :name, :description, :team, presence: true

  default_scope -> { order(order: :asc) }
end
