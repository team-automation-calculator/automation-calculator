require 'rails_helper'

# rack_test does not run JavaScript, so the Delete button's data-confirm
# dialog is skipped and the collapsed archived list is still in the page.
RSpec.describe 'Archiving and deleting scenarios', type: :feature do
  let(:scenario) { AutomationScenario.last }

  before do
    Capybara.reset_session!
    visit '/'
    click_on 'Continue as Guest'
    scenario.update!(name: 'Weekly report')
    visit automation_scenarios_path
  end

  it 'lists the new scenario as active' do
    expect(page).to have_css('.automation-scenario', text: 'Weekly report')
  end

  it 'has no archived section before anything is archived' do
    expect(page).to have_no_css('.archived-scenarios')
  end

  context 'when the scenario is archived' do
    before do
      within('.automation-scenario', text: 'Weekly report') { click_on 'Archive' }
    end

    it 'confirms the archive' do
      expect(page).to have_text('Archived "Weekly report".')
    end

    it 'moves it out of the active list' do
      expect(page).to have_no_css('.automation-scenario', text: 'Weekly report')
    end

    it 'lists it under archived scenarios' do
      expect(page).to have_css('.archived-scenario', text: 'Weekly report')
    end

    it 'marks it as archived on its page' do
      click_on 'Weekly report'
      expect(page).to have_css('.badge', text: 'Archived')
    end

    it 'restores it on unarchive' do
      within('.archived-scenario', text: 'Weekly report') { click_on 'Unarchive' }
      expect(page).to have_css('.automation-scenario', text: 'Weekly report')
    end

    it 'deletes it from the archived list' do
      within('.archived-scenario', text: 'Weekly report') { click_on 'Delete' }
      expect(AutomationScenario.exists?(scenario.id)).to be false
    end
  end

  context 'when the scenario is deleted' do
    before do
      within('.automation-scenario', text: 'Weekly report') { click_on 'Delete' }
    end

    it 'confirms the deletion' do
      expect(page).to have_text('Deleted "Weekly report".')
    end

    it 'removes it from the list' do
      expect(page).to have_no_css('.automation-scenario', text: 'Weekly report')
    end
  end

  # The notice names the scenario and travels in the cookie-stored session
  # (4 KB); names have no length limit, so it must be truncated.
  context 'when the scenario name is longer than the session cookie' do
    before do
      scenario.update!(name: "Long #{'x' * 5000}")
      visit automation_scenarios_path
      within('.automation-scenario', text: 'Long') { click_on 'Archive' }
    end

    it 'archives it and shows a shortened notice' do
      expect(page).to have_text('Archived "Long xxx')
    end
  end

  context 'when deleting from the scenario page' do
    before do
      click_on 'Weekly report'
      within('.scenario-actions') { click_on 'Delete' }
    end

    it 'returns to the list without the scenario' do
      expect(page).to have_no_css('.automation-scenario', text: 'Weekly report')
    end
  end
end
