# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PartnerItemComponent, type: :component do
  let(:item) do
    create(:sponsor, name: '唯晶科技', url: 'https://www.winkingworks.com/zh-TW/',
                     description: '<p>贊助 <strong>說明</strong></p>')
  end

  given_a_component { described_class.new(item:) }
  when_rendered

  it { is_expected.to have_css('img') }
  it { is_expected.to have_link('唯晶科技') }
  it { is_expected.to have_css('.trix-content strong', text: '說明') }
end
