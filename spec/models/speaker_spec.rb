# frozen_string_literal: true

require 'rails_helper'

RSpec.describe(Speaker) do
  it { is_expected.to(validate_presence_of(:name)) }
  it { is_expected.to(validate_presence_of(:description)) }
  it { is_expected.to(validate_presence_of(:avatar)) }

  describe 'slug uniqueness' do
    let(:main) { Site.find_by(tenant_name: 'main') }

    # Each year is a tenant, so two years using the same speaker slug is normal and
    # their URLs are told apart by domain. Production already has 39 such slugs.
    it 'lets two sites use the same slug' do
      create(:speaker, slug: 'shared-slug')
      other = build(:speaker, slug: 'shared-slug', site_id: main.id + 1)

      # A second site is expressed by its id — speakers.site_id carries no foreign key,
      # and the write skips validation, which would ask for that site to exist. The row
      # is written, not merely validated: only a write meets the database index.
      ActsAsTenant.without_tenant { expect { other.save!(validate: false) }.not_to(raise_error) }
    end

    it 'refuses a duplicate slug within one site' do
      create(:speaker, slug: 'taken-slug')

      expect(build(:speaker, slug: 'taken-slug')).not_to(be_valid)
    end
  end
end
