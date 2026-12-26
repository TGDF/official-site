# frozen_string_literal: true

require "test_helper"

class SitemapsTest < ActionDispatch::IntegrationTest
  setup do
    @published = news(:published)
    @draft = news(:draft)
    @speaker = speakers(:speaker)
    @other_news = create_other_site_news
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

  test "leaves out the indie spaces page when the site has closed indie spaces" do
    visit_sitemap(indie_spaces_status: "closed")

    assert_empty(locations.select { |location| location.include?("/indie_spaces") })
  end

  test "lists only the home page while the year only calls for proposals" do
    visit_sitemap(**only_proposals)

    assert_equal [ "http://#{TEST_SITE_DOMAIN}/", "http://#{TEST_SITE_DOMAIN}/en" ], locations
  end

  private

  def create_other_site_news
    ActsAsTenant.with_tenant(sites(:other)) do
      News.create!(title: "其他站台消息", slug: "other-site-news", content: "<p>內容</p>", status: :published,
                   author: admin_users(:admin), thumbnail: fixture_file_upload("TGDF.png"))
    end
  end

  def visit_sitemap(**options)
    ActsAsTenant.current_tenant.update!(options)
    get "/sitemap.xml"
  end

  def locations
    Nokogiri::XML(response.body).remove_namespaces!.xpath("//url/loc").map(&:text)
  end
end
