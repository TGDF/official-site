# frozen_string_literal: true

require 'rails_helper'

RSpec.describe('Admin rich text editor', :js) do
  let(:admin) { create(:admin_user) }
  let(:toolbar) { find('lexxy-editor#news_content lexxy-toolbar') }

  before { sign_in admin }

  def save_news
    click_on '更新News'
    expect(page).to(have_current_path(admin_news_index_path))
  end

  describe 'toolbar' do
    before { visit new_admin_news_path }

    it 'offers what the former editor offered' do
      %w[format bold italic link quote unordered-list ordered-list table image undo redo].each do |name|
        expect(toolbar).to(have_button(name:))
      end
    end

    it 'leaves out formatting the former editor lacked' do
      %w[underline strikethrough divider code file highlight].each do |name|
        expect(toolbar).to(have_no_button(name:))
      end
    end
  end

  describe 'image upload' do
    let(:news) { create(:news, content: '<p>內文</p>') }

    before do
      visit edit_admin_news_path(news)
      attach_file(Rails.root.join('spec/support/brands/logos/TGDF.png')) { toolbar.find_button(name: 'image').click }
      find('lexxy-editor#news_content figure img') # the upload has finished
    end

    it 'stores the upload as an attachment of the rich text' do
      save_news

      expect(news.reload.content.embeds.map { |embed| embed.blob.filename.to_s }).to(eq([ 'TGDF.png' ]))
    end
  end

  describe 'legacy content' do
    let(:legacy_html) { '<p>舊內容</p><figure class="image"><img src="/uploads/image/file/1/legacy.png"></figure>' }
    let(:news) { create(:news, content: legacy_html) }

    before do
      visit edit_admin_news_path(news)
      find('lexxy-editor#news_content img', visible: :all) # the editor has loaded the content
      save_news
      visit news_path(id: news)
    end

    it 'keeps displaying images CKEditor inserted after a save' do
      expect(page).to(have_css('img[src$="/uploads/image/file/1/legacy.png"]', visible: :all))
    end
  end
end
