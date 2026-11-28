require 'rails_helper'

RSpec.describe Solution, type: :model do
  let(:solution) { create(:solution) }

  describe 'validations' do
    it { is_expected.to validate_numericality_of(:initial_cost).only_integer }
    it { is_expected.to validate_numericality_of(:iteration_cost).only_integer }
    it { is_expected.to belong_to(:automation_scenario) }

    specify do
      expect(subject)
        .to validate_numericality_of(:iteration_cost)
        .is_greater_than_or_equal_to(0)
    end

    specify do
      expect(subject)
        .to validate_numericality_of(:initial_cost)
        .is_greater_than_or_equal_to(0)
    end

    it 'accepts 0 for both costs' do
      expect(build(:solution, initial_cost: 0, iteration_cost: 0)).to be_valid
    end
  end
end
