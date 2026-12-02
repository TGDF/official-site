# frozen_string_literal: true

require 'rails_helper'

RSpec.describe('Sitemaps') do
  let!(:published) { create(:news, status: :published) }
  let!(:draft) { create(:news, status: :draft) }
  let!(:speaker) { create(:speaker) }
  let!(:other_news) { ActsAsTenant.with_tenant(create(:site)) { create(:news, status: :published) } }
  let(:indie_space_disabled) { false }

  def locations
    Nokogiri::XML(response.body).remove_namespaces!.xpath('//url/loc').map(&:text)
  end

  before do
    ActsAsTenant.current_tenant.update!(indie_space_disabled:)
    get('/sitemap.xml')
  end

  it 'lists the published news of this site' do
    expect(locations).to(include("http://#{TEST_SITE_DOMAIN}/news/#{published.slug}"))
  end

  it 'leaves out news that is not published' do
    expect(locations).not_to(include(a_string_ending_with("/news/#{draft.slug}")))
  end

  it 'leaves out the news of another site' do
    expect(locations).not_to(include(a_string_ending_with("/news/#{other_news.slug}")))
  end

  it 'lists the speakers of this site' do
    expect(locations).to(include("http://#{TEST_SITE_DOMAIN}/speakers/#{speaker.slug}"))
  end

  it 'lists each page in the other languages' do
    expect(locations).to(include("http://#{TEST_SITE_DOMAIN}/en/news/#{published.slug}"))
  end

  it 'lists no path that redirects to the default language' do
    expect(locations).not_to(include(a_string_including('/zh-TW')))
  end

  it 'lists the indie spaces page while it is open' do
    expect(locations).to(include("http://#{TEST_SITE_DOMAIN}/indie_spaces"))
  end

  context 'when the site has closed indie spaces' do
    let(:indie_space_disabled) { true }

    it 'leaves out the page that redirects home' do
      expect(locations).not_to(include(a_string_including('/indie_spaces')))
    end
  end
end
