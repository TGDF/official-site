# frozen_string_literal: true

require 'rails_helper'

RSpec.describe(Speaker) do
  it { is_expected.to(validate_presence_of(:name)) }
  it { is_expected.to(validate_presence_of(:description)) }
  it { is_expected.to(validate_presence_of(:avatar)) }

  describe 'slug uniqueness' do
    # Each year is a site, so two years using the same speaker slug is normal and their
    # URLs are told apart by domain. The row is written, not merely validated: only a
    # write meets the database index.
    it 'lets two sites use the same slug' do
      create(:speaker, slug: 'shared-slug')
      other = ActsAsTenant.with_tenant(create(:site)) { build(:speaker, slug: 'shared-slug') }

      ActsAsTenant.with_tenant(other.site) { expect { other.save! }.not_to(raise_error) }
    end

    it 'refuses a duplicate slug within one site' do
      create(:speaker, slug: 'taken-slug')

      expect(build(:speaker, slug: 'taken-slug')).not_to(be_valid)
    end
  end
end
