# frozen_string_literal: true

require 'rails_helper'

RSpec.describe('Admin::Agendas') do
  let(:admin) { create(:admin_user) }
  let(:agenda) { create(:agenda) }

  before { sign_in admin }

  describe '#index' do
    let!(:agendas) { create_list(:agenda, 5) }

    it 'can see all agenda' do
      visit admin_agendas_path
      agendas.each { |agenda| expect(page).to(have_text(agenda.subject)) }
    end
  end

  describe '#new', :js do
    # The browser submits asynchronously; the record exists once the list is shown.
    def create_agenda
      click_on '新增Agenda'
      expect(page).to(have_current_path(admin_agendas_path))
    end

    it 'can add new agenda' do
      visit new_admin_agenda_path
      fill_in 'agenda_subject', with: 'Example'
      fill_in_rich_text 'agenda_description', with: 'Example Content'
      create_agenda
      expect(page).to(have_table(text: 'Example'))
    end

    it 'does not assign a translation when none is selected' do
      visit new_admin_agenda_path
      fill_in 'agenda_subject', with: 'Example'
      fill_in_rich_text 'agenda_description', with: 'Example Content'
      create_agenda
      expect(Agenda.last.translated?).to(be(false))
    end

    it 'assigns the selected time on create' do # rubocop:disable RSpec/ExampleLength
      time = create(:agenda_time)
      visit new_admin_agenda_path
      fill_in 'agenda_subject', with: 'Example'
      fill_in_rich_text 'agenda_description', with: 'Example Content'
      select time.label, from: 'agenda[time_id]'
      create_agenda
      expect(Agenda.last.time).to(eq(time))
    end

    it 'leaves the room unset when none is picked' do # rubocop:disable RSpec/ExampleLength
      create(:room)
      visit new_admin_agenda_path
      fill_in 'agenda_subject', with: 'Example'
      fill_in_rich_text 'agenda_description', with: 'Example Content'
      create_agenda
      expect(Agenda.last.room).to(be_nil)
    end

    it 'leaves the time unset when none is picked' do # rubocop:disable RSpec/ExampleLength
      create(:agenda_time)
      visit new_admin_agenda_path
      fill_in 'agenda_subject', with: 'Example'
      fill_in_rich_text 'agenda_description', with: 'Example Content'
      create_agenda
      expect(Agenda.last.time).to(be_nil)
    end

    it 'renders begin_at as a free-form text field' do
      visit new_admin_agenda_path
      expect(page).to(have_field('agenda_begin_at', type: 'text'))
    end

    it 'renders end_at as a free-form text field' do
      visit new_admin_agenda_path
      expect(page).to(have_field('agenda_end_at', type: 'text'))
    end

    it 'keeps only the clock part of a submitted time' do # rubocop:disable RSpec/ExampleLength
      visit new_admin_agenda_path
      fill_in 'agenda_subject', with: 'Example'
      fill_in_rich_text 'agenda_description', with: 'Example Content'
      fill_in 'agenda_begin_at', with: '2026-07-16 16:30'
      fill_in 'agenda_end_at', with: '2026-07-16 17:00'
      create_agenda
      expect(Agenda.last).to(have_attributes(begin_at: '16:30', end_at: '17:00'))
    end
  end

  describe '#edit' do
    it 'can edit agenda' do
      visit edit_admin_agenda_path(agenda)
      fill_in 'agenda_subject', with: 'New agenda Name'
      click_on '更新Agenda'
      expect(page).to(have_text('New agenda Name'))
    end

    it 'assigns the selected time on update' do
      time = create(:agenda_time)
      visit edit_admin_agenda_path(agenda)
      select time.label, from: 'agenda[time_id]'
      click_on '更新Agenda'
      expect(agenda.reload.time).to(eq(time))
    end
  end

  describe '#destroy' do
    let!(:agenda) { create(:agenda) }

    it 'can destroy agenda' do
      visit admin_agendas_path

      within first('td', text: agenda.subject).first(:xpath, './/..') do
        click_on 'Destroy'
      end

      expect(page).to(have_no_text(agenda.subject))
    end
  end
end
