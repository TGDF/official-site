# frozen_string_literal: true

require 'rails_helper'

RSpec.describe('Pages') do
  context 'when the site has no description' do
    before { get('/') }

    it 'introduces the forum with the default paragraph' do
      expect(response.parsed_body.at_css('#about .prose p')&.text).to(eq(I18n.t('site_introduce').gsub(%r{</?p>}, '').strip))
    end
  end

  context 'when the site has a description' do
    before do
      Site.find_by(tenant_name: 'main').update!(description: '<p>Site <strong>intro</strong></p>')
      get('/')
    end

    it 'shows the description as rich text' do
      expect(response.parsed_body.at_css('#about .prose strong')&.text).to(eq('intro'))
    end
  end
end
