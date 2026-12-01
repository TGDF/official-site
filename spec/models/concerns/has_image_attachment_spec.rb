# frozen_string_literal: true

require 'rails_helper'

RSpec.describe HasImageAttachment do
  let(:image) { Rails.root.join('spec/support/brands/logos/TGDF.png') }
  let(:site) { Site.find_by(tenant_name: 'main') }

  def attach_logo(filename = 'logo.png')
    site.logo.attach(io: image.open, filename: filename, content_type: 'image/png')
  end

  describe '#<field>_url' do
    it 'serves the default asset without an image' do
      expect(site.logo_url).to eq('logo.png')
    end

    it 'is nil without an image or a default' do
      expect(build(:speaker, avatar: nil).avatar_url).to be_nil
    end

    it 'serves the original without a variant' do
      attach_logo
      expect(site.logo_url).to be_a(ActiveStorage::Attached::One)
    end

    # Variants already processed under the transformations hash keep being served.
    it 'serves the named variant under the key its transformations always had' do
      attach_logo
      expect(site.logo_url(:default).variation.key)
        .to eq(site.logo.variant(ImageVariants::SITE_LOGO[:default]).variation.key)
    end
  end

  # Site's logo carries no presence validation, so a removal goes through end to end.
  describe 'removal' do
    before { attach_logo }

    it 'purges the image once saved' do
      site.update!(remove_logo: '1')
      expect(site.reload.logo).not_to be_attached
    end

    it 'keeps a replacement uploaded in the same request' do
      site.remove_logo = '1'
      site.logo = Rack::Test::UploadedFile.new(image, 'image/png', original_filename: 'replacement.png')
      site.save!

      expect(site.reload.logo.filename.to_s).to eq('replacement.png')
    end

    it 'leaves the image until the save commits' do
      ActiveRecord::Base.transaction do
        site.update!(remove_logo: '1')
        raise ActiveRecord::Rollback
      end

      expect(site.reload.logo.blob.service.exist?(site.logo.key)).to be(true)
    end
  end

  describe 'removal of a required image' do
    let(:speaker) { create(:speaker) }

    before { speaker.remove_avatar = '1' }

    it 'is rejected' do
      expect(speaker).not_to be_valid
    end

    it 'keeps the stored image, so the form still shows it' do
      speaker.save

      expect(speaker.reload.avatar).to be_attached
    end
  end
end
