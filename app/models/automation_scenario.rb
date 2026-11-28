class AutomationScenario < ApplicationRecord
  belongs_to :owner, polymorphic: true
  has_many :solutions, dependent: :destroy
  has_many :iterations, dependent: :destroy

  validates :iteration_count,
            numericality: { only_integer: true, greater_than: 0 }

  accepts_nested_attributes_for :solutions, reject_if: lambda { |attributes|
    attributes[:initial_cost].blank? || attributes[:iteration_cost].blank?
  }

  scope :active, -> { where(archived_at: nil) }
  scope :archived, -> { where.not(archived_at: nil) }

  def archived?
    archived_at.present?
  end

  # Archiving an archived scenario keeps its original archived_at.
  def archive!(at: Time.current)
    return if archived?

    update!(archived_at: at)
  end

  def unarchive!
    update!(archived_at: nil)
  end

  def display_name
    name.presence || "Automation Scenario ##{id}"
  end

  def solutions_combinations
    solutions.select(&:persisted?).combination(2).map do |solution1, solution2|
      SolutionPair.new solution1, solution2
    end
  end
end

# == Schema Information
#
# Table name: automation_scenarios
#
#  id              :bigint(8)        not null, primary key
#  owner_type      :string
#  owner_id        :bigint(8)
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  iteration_count :integer          default(10)
#  name            :string
#  archived_at     :datetime
#
