# An archived scenario is hidden from its owner's list but kept, and can be
# restored; a nil archived_at means the scenario is active. Not indexed:
# every query filters by owner first, which the owner index already covers.
class AddArchivedAtToAutomationScenarios < ActiveRecord::Migration[8.1]
  def change
    add_column :automation_scenarios, :archived_at, :datetime
  end
end
