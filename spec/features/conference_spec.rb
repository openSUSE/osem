# frozen_string_literal: true

require 'spec_helper'

feature Conference do
  let(:user) { create(:admin) }

  describe 'admin' do
    let(:conference) { create(:conference) }

    scenario 'adds a new conference', feature: true, js: true do
      expected_count = Conference.count + 1
      sign_in user

      visit new_admin_conference_path

      fill_in 'conference_title', with: 'Example Con'
      fill_in 'conference_short_title', with: 'ExCon'

      select('(GMT+01:00) Berlin', from: 'conference[timezone]')

      today = Time.zone.today - 1
      fill_in 'conference_start_date', with: today.strftime('%Y/%m/%d')
      fill_in 'conference_end_date', with: (today + 7).strftime('%Y/%m/%d')
      click_button 'Create Conference'

      within('#flash') { expect(page).to have_text('Conference was successfully created.') }
      expect(Conference.count).to eq(expected_count)
      user.reload
      expect(user.has_cached_role? :organizer, Conference.last).to be(true)
    end

    scenario 'update conference', feature: true, js: true do
      conference = create(:conference)
      organizer = create(:organizer, resource: conference)

      expected_count = Conference.count

      sign_in organizer
      visit edit_admin_conference_path(conference.short_title)

      fill_in 'conference_title', with: 'New Con'
      fill_in 'conference_short_title', with: 'NewCon'

      day = Time.zone.today + 10
      fill_in 'conference_start_date', with: day.strftime('%Y/%m/%d')
      fill_in 'conference_end_date', with: (day + 7).strftime('%Y/%m/%d')
      page.accept_alert do
        click_button 'Update Conference'
      end

      within('#flash') { expect(page).to have_text('Conference was successfully updated.') }

      conference.reload
      expect(conference.title).to eq('New Con')
      expect(conference.short_title).to eq('NewCon')
      expect(Conference.count).to eq(expected_count)
    end
  end

  describe 'upcoming conferences' do
    scenario 'shows a message when there are no upcoming conferences' do
      create(:user)

      visit root_path

      expect(page).to have_text('There are currently no upcoming conferences.')
    end

    scenario 'does not show the message when there is an upcoming conference' do
      create(:conference, title: 'ExampleCon')

      visit root_path

      expect(page).to have_text('ExampleCon')
      expect(page).to have_no_text('There are currently no upcoming conferences.')
    end
  end
end
