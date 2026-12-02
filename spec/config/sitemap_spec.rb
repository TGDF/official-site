# frozen_string_literal: true

require 'rails_helper'

RSpec::Matchers.define_negated_matcher(:exclude, :include)

RSpec.describe('sitemap:refresh', type: :task) do
  let(:root) { Dir.mktmpdir }
  let(:other) { create(:site) }
  let!(:main_news) { create(:news) }
  let!(:other_news) { ActsAsTenant.with_tenant(other) { create(:news) } }

  def sitemap_of(site)
    Dir[File.join(root, 'sitemaps', site.domain.split('.').first, '*.xml')].map { File.read(_1) }.join
  end

  before do
    SitemapGenerator::Sitemap.public_path = root
    SitemapGenerator::Sitemap.compress = false
    SitemapGenerator::Sitemap.verbose = false
    SitemapGenerator::Interpreter.run(config_file: Rails.root.join('config/sitemap.rb').to_s)
  end

  after { FileUtils.remove_entry(root) }

  it 'lists only the news of its own site' do
    expect(sitemap_of(ActsAsTenant.current_tenant))
      .to(include("/news/#{main_news.slug}").and(exclude("/news/#{other_news.slug}")))
  end

  it 'lists the news of another site under that site' do
    expect(sitemap_of(other)).to(include("/news/#{other_news.slug}").and(exclude("/news/#{main_news.slug}")))
  end
end
