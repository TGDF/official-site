# frozen_string_literal: true

class Site < ApplicationRecord
  include HasImageAttachment

  translates :name
  translates :description, :indie_space_description, backend: Mobility::Backends::ActiveRecord::RichText
  has_rich_text :cfp_description

  has_one_image :logo, variants: ImageVariants::SITE_LOGO, default: "logo.png"
  has_one_image :figure, variants: ImageVariants::SITE_FIGURE, default: "about/about-img.jpg"

  SiteOption.each do |option|
    store_attribute :options, option[:name], option[:type]
  end

  validates :name, :domain, :tenant_name, presence: true
  validates :domain, format: /\A[a-z0-9]+([-.]{1}[a-z0-9]+)*\.[a-z]+\z/ix, uniqueness: true
  validates :tenant_name, format: /\A[a-z0-9]+([_a-z0-9]+)*[a-z0-9]+\z/ix

  scope :recent, -> { order(updated_at: :desc) }
  default_scope -> { order(created_at: :desc) }
end
