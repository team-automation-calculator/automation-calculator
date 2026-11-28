require 'rails_helper'

RSpec.describe AutomationScenario, type: :model do
  subject(:automation_scenario) { create(:automation_scenario) }

  describe 'validations' do
    it { is_expected.to belong_to(:owner) }

    specify do
      expect(subject).to validate_numericality_of(:iteration_count).only_integer
    end

    specify do
      expect(subject)
        .to validate_numericality_of(:iteration_count)
        .is_greater_than(0)
    end
  end

  describe 'archiving' do
    let!(:archived_scenario) { create(:automation_scenario, :archived) }

    before { automation_scenario }

    describe '.active' do
      it 'returns only scenarios without archived_at' do
        expect(described_class.active).to contain_exactly(automation_scenario)
      end
    end

    describe '.archived' do
      it 'returns only scenarios with archived_at' do
        expect(described_class.archived).to contain_exactly(archived_scenario)
      end
    end

    describe '#archived?' do
      it { expect(automation_scenario).not_to be_archived }
      it { expect(archived_scenario).to be_archived }
    end

    describe '#archive!' do
      let(:archived_time) { Time.zone.parse('2026-11-28 12:00:00') }

      it 'stamps archived_at with the given time' do
        automation_scenario.archive!(at: archived_time)
        expect(automation_scenario.reload.archived_at).to eq archived_time
      end

      it 'keeps the original archived_at when already archived' do
        original = archived_scenario.archived_at
        archived_scenario.archive!(at: archived_time)
        expect(archived_scenario.reload.archived_at).to eq original
      end

      it 'defaults archived_at to the current time' do
        automation_scenario.archive!
        expect(automation_scenario.reload.archived_at)
          .to be_within(1.minute).of(Time.current)
      end
    end

    describe '#unarchive!' do
      it 'clears archived_at' do
        archived_scenario.unarchive!
        expect(archived_scenario.reload).not_to be_archived
      end
    end
  end

  describe '.solutions_combinations' do
    before do
      create_list :solution, solution_count,
                  automation_scenario: automation_scenario
    end

    context 'with 2 solutions' do
      let(:solution_count) { 2 }

      its('solutions_combinations.size') { is_expected.to eq 1 }
    end

    context 'with 3 solutions' do
      let(:solution_count) { 3 }

      its('solutions_combinations.size') { is_expected.to eq 3 }
    end
  end
end
