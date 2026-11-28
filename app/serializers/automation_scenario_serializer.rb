class AutomationScenarioSerializer < ActiveModel::Serializer
  attributes :id, :iteration_count, :display_name, :archived, :archived_at

  has_many :solutions do
    object.solutions.reject(&:new_record?)
  end

  def archived
    object.archived?
  end
end
