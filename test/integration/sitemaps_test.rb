# frozen_string_literal: true

require "test_helper"

class SitemapsTest < ActionDispatch::IntegrationTest
  setup do
    @published = create(:news, status: :published)
    @draft = create(:news, status: :draft)
    @speaker = create(:speaker)
    @other_news = ActsAsTenant.with_tenant(create(:site)) { create(:news, status: :published) }
  end

  test "lists the published news of this site" do
    visit_sitemap

    assert_includes locations, "http://#{TEST_SITE_DOMAIN}/news/#{@published.slug}"
  end

  test "leaves out news that is not published" do
    visit_sitemap

    assert_empty(locations.select { |location| location.end_with?("/news/#{@draft.slug}") })
  end

  test "leaves out the news of another site" do
    visit_sitemap

    assert_empty(locations.select { |location| location.end_with?("/news/#{@other_news.slug}") })
  end

  test "lists the speakers of this site" do
    visit_sitemap

    assert_includes locations, "http://#{TEST_SITE_DOMAIN}/speakers/#{@speaker.slug}"
  end

  test "lists each page in the other languages" do
    visit_sitemap

    assert_includes locations, "http://#{TEST_SITE_DOMAIN}/en/news/#{@published.slug}"
  end

  test "lists no path that redirects to the default language" do
    visit_sitemap

    assert_empty(locations.select { |location| location.include?("/zh-TW") })
  end

  test "lists the indie spaces page while it is open" do
    visit_sitemap

    assert_includes locations, "http://#{TEST_SITE_DOMAIN}/indie_spaces"
  end

  test "leaves out the indie spaces page that redirects home when the site has closed indie spaces" do
    visit_sitemap(indie_space_disabled: true)

    assert_empty(locations.select { |location| location.include?("/indie_spaces") })
  end

  private

  def visit_sitemap(indie_space_disabled: false)
    ActsAsTenant.current_tenant.update!(indie_space_disabled:)
    get "/sitemap.xml"
  end

  def locations
    Nokogiri::XML(response.body).remove_namespaces!.xpath("//url/loc").map(&:text)
  end
end
