# frozen_string_literal: true

require 'rails_helper'

RSpec.describe(Site) do
  it { is_expected.to(validate_presence_of(:name)) }
  it { is_expected.to(validate_presence_of(:domain)) }
  it { is_expected.to(validate_presence_of(:tenant_name)) }

  it { is_expected.to(allow_value('tgdf.tw').for(:domain)) }
  it { is_expected.not_to(allow_value('-other.tgdf.tw').for(:domain)) }
  it { is_expected.to(allow_value('tgdf_tw').for(:tenant_name)) }
  it { is_expected.not_to(allow_value('tgdf.tw').for(:tenant_name)) }

  describe 'domain' do
    subject { create(:site) }

    it { is_expected.to(validate_uniqueness_of(:domain)) }
  end

  describe 'destroy' do
    let(:main) { ActsAsTenant.current_tenant }
    let(:other) { create(:site) }

    def year_data
      agenda = create(:agenda, time: create(:agenda_time))
      create(:agendas_speaker, agenda:)
      create(:sponsor)
      create(:news)
    end

    def rows_of(site)
      [ Agenda, AgendaTime, AgendaDay, AgendasSpeaker, Speaker, Sponsor, SponsorLevel, News ]
        .sum { |model| ActsAsTenant.without_tenant { model.where(site:).count } }
    end

    before do
      year_data
      ActsAsTenant.with_tenant(other) { year_data }
    end

    it 'removes the rows of its year' do
      expect { other.destroy! }.to(change { rows_of(other) }.to(0))
    end

    it 'leaves the rows of other years' do
      expect { other.destroy! }.not_to(change { rows_of(main) })
    end
  end
end
