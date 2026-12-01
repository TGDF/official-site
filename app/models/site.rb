# frozen_string_literal: true

class Site < ApplicationRecord
  include HasMigratedUpload

  translates :name
  translates :description, :indie_space_description, backend: Mobility::Backends::ActiveRecord::RichText
  has_rich_text :cfp_description

  mount_uploader :logo, SiteLogoUploader
  mount_uploader :figure, SiteFigureUploader

  has_migrated_upload :logo, variants: ImageVariants::SITE_LOGO
  has_migrated_upload :figure, variants: ImageVariants::SITE_FIGURE

  SiteOption.each do |option|
    store_attribute :options, option[:name], option[:type]
  end

  validates :name, :domain, :tenant_name, presence: true
  validates :domain, format: /\A[a-z0-9]+([-.]{1}[a-z0-9]+)*\.[a-z]+\z/ix
  validates :tenant_name, format: /\A[a-z0-9]+([_a-z0-9]+)*[a-z0-9]+\z/ix

  scope :recent, -> { order(updated_at: :desc) }
  default_scope -> { order(created_at: :desc) }

  after_create -> { Apartment::Tenant.create(tenant_name) }
  before_destroy :drop_tenant_schema

  private

  def drop_tenant_schema
    Apartment::Tenant.drop(tenant_name)
  rescue Apartment::TenantNotFound => e
    Rails.logger.warn("Tenant schema not found during destroy: #{e.message}")
  end
end
