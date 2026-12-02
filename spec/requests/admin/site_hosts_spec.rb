# frozen_string_literal: true

require 'rails_helper'

RSpec.describe('Admin site hosts') do
  before { sign_in(create(:admin_user)) }

  context 'when the host belongs to a site' do
    it('edits the site options') { expect(get(edit_admin_options_path)).to(eq(200)) }
    it('hides the site list') { expect(get(admin_sites_path)).to(eq(404)) }
  end

  context 'when no site owns the host' do
    before { host!('admin.example.localhost') }

    it('lists the sites') { expect(get(admin_sites_path)).to(eq(200)) }
    it('hides the site options') { expect(get(edit_admin_options_path)).to(eq(404)) }
    it('sends site content back to the dashboard') { expect(get(admin_sponsors_path)).to(redirect_to(admin_root_path)) }
  end
end
