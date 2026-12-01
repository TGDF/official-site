# frozen_string_literal: true

require 'rails_helper'

RSpec.describe('Admin::DirectUploads') do
  let(:file) { Rails.root.join('spec/support/brands/logos/TGDF.png') }
  let(:blob_params) do
    {
      blob: {
        filename: 'TGDF.png', content_type: 'image/png', byte_size: file.size,
        checksum: OpenSSL::Digest::MD5.base64digest(file.read)
      }
    }
  end

  def request_upload
    post(admin_direct_uploads_path, params: blob_params, as: :json)
  end

  context 'when an admin is signed in' do
    before do
      sign_in(create(:admin_user))
      request_upload
    end

    it 'answers with a signed blob id' do
      expect(ActiveStorage::Blob.find_signed(response.parsed_body['signed_id'])).to(have_attributes(filename: 'TGDF.png'))
    end

    it 'answers with where to upload the file' do
      expect(response.parsed_body.dig('direct_upload', 'url')).to(be_present)
    end
  end

  context 'when no one is signed in' do
    before { request_upload }

    it 'refuses the upload' do
      expect(response).to(have_http_status(:unauthorized))
    end

    it 'creates no blob' do
      expect(ActiveStorage::Blob.count).to(eq(0))
    end
  end

  it 'keeps the public direct upload route closed' do
    post('/rails/active_storage/direct_uploads', params: blob_params, as: :json)

    expect(response).to(have_http_status(:not_found))
  end
end
