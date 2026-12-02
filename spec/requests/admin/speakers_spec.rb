# frozen_string_literal: true

require 'rails_helper'

RSpec.describe('Admin::Speakers') do
  let(:speaker) { create(:speaker) }

  def upload(filename)
    Rack::Test::UploadedFile.new(Rails.root.join('spec/support/avatars/Aotoki.jpg'), 'image/jpeg',
                                 original_filename: filename)
  end

  before { sign_in(create(:admin_user)) }

  describe 'the screens' do
    it('lists the speakers') { expect(get(admin_speakers_path)).to(eq(200)) }
    it('offers a new form') { expect(get(new_admin_speaker_path)).to(eq(200)) }
    it('offers an edit form') { expect(get(edit_admin_speaker_path(speaker))).to(eq(200)) }
  end

  describe 'creating' do
    let(:fields) { { name: 'Aotoki', slug: 'aotoki', description: '<p>Hi</p>' } }

    it 'stores the uploaded avatar' do
      post(admin_speakers_path, params: { speaker: fields.merge(avatar: upload('aotoki.jpg')) })
      expect(Speaker.friendly.find('aotoki').avatar.filename.to_s).to(eq('aotoki.jpg'))
    end

    it 'refuses a speaker without an avatar' do
      post(admin_speakers_path, params: { speaker: fields })
      expect(response).to(have_http_status(:unprocessable_content))
    end
  end

  describe 'updating' do
    it 'replaces the avatar' do
      patch(admin_speaker_path(speaker), params: { speaker: { avatar: upload('new.jpg') } })
      expect(speaker.reload.avatar.filename.to_s).to(eq('new.jpg'))
    end

    it 'refuses to remove the required avatar' do
      patch(admin_speaker_path(speaker), params: { speaker: { remove_avatar: '1' } })
      expect(speaker.reload.avatar).to(be_attached)
    end
  end

  it 'deletes a speaker' do
    delete(admin_speaker_path(speaker))
    expect(Speaker.exists?(speaker.id)).to(be(false))
  end
end
