# frozen_string_literal: true

require 'rails_helper'

RSpec.describe('Admin::Sponsors') do
  let(:level) { create(:sponsor_level) }
  let(:sponsor) { create(:sponsor, level:) }

  def upload(filename)
    Rack::Test::UploadedFile.new(Rails.root.join('spec/support/brands/logos/TGDF.png'), 'image/png',
                                 original_filename: filename)
  end

  before { sign_in(create(:admin_user)) }

  describe 'the screens' do
    it('lists the sponsors') { expect(get(admin_sponsors_path)).to(eq(200)) }
    it('offers a new form') { expect(get(new_admin_sponsor_path)).to(eq(200)) }
    it('offers an edit form') { expect(get(edit_admin_sponsor_path(sponsor))).to(eq(200)) }
  end

  describe 'creating' do
    it 'stores the uploaded logo' do
      post(admin_sponsors_path, params: { sponsor: { name: 'Rayark', level_id: level.id, logo: upload('rayark.png') } })
      expect(Sponsor.i18n.find_by!(name: 'Rayark').logo.filename.to_s).to(eq('rayark.png'))
    end

    it 'refuses a sponsor without a logo' do
      post(admin_sponsors_path, params: { sponsor: { name: 'Rayark', level_id: level.id } })
      expect(response).to(have_http_status(:unprocessable_content))
    end
  end

  describe 'updating' do
    it 'replaces the logo' do
      patch(admin_sponsor_path(sponsor), params: { sponsor: { logo: upload('new.png') } })
      expect(sponsor.reload.logo.filename.to_s).to(eq('new.png'))
    end

    it 'refuses to remove the required logo' do
      patch(admin_sponsor_path(sponsor), params: { sponsor: { remove_logo: '1' } })
      expect(sponsor.reload.logo).to(be_attached)
    end
  end

  it 'deletes a sponsor' do
    delete(admin_sponsor_path(sponsor))
    expect(Sponsor.exists?(sponsor.id)).to(be(false))
  end
end
