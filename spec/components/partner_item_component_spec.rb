# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PartnerItemComponent, type: :component do
  let(:item) { create(:partner, name: '唯晶科技', url: 'https://www.winkingworks.com/zh-TW/', description: "第一段\n\n第二段") }

  given_a_component { described_class.new(item:) }
  when_rendered

  it { is_expected.to have_css('img') }
  it { is_expected.to have_link('唯晶科技') }
  it { is_expected.to have_css('p', text: '第二段') }

  context 'when the item is a sponsor' do
    let(:item) { create(:sponsor, description: '<p>贊助 <strong>說明</strong></p>') }

    it { is_expected.to have_css('.trix-content strong', text: '說明') }
  end
end
