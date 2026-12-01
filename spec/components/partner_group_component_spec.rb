# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PartnerGroupComponent, type: :component do
  let(:group) { create(:sponsor_level, name: '媒體夥伴') }

  given_a_component { described_class.new(group:) }
  when_rendered

  it { is_expected.to have_text('媒體夥伴') }
end
