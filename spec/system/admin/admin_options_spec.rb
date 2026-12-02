# frozen_string_literal: true

require 'rails_helper'

RSpec.describe('Admin::Options', level: :feature) do
  let(:admin) { create(:admin_user) }

  before { sign_in admin }

  describe '#edit' do
    it 'can edit ste options' do
      visit edit_admin_options_path
      fill_in 'site_ticket_personal_price', with: '1500'
      click_on '更新Site', match: :first
      # TODO: Improve check to ensure correct field is shown
      visit root_path
      expect(page).to(have_text('1500'))
    end
  end
end
