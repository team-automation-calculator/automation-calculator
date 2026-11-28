# Logs an owner's archive, restore or delete of @automation_scenario, so a
# scenario that "disappeared" can be traced to who removed it and from where.
# Names the owner by id only: the scenario name is the owner's content and
# stays out of the log.
module ScenarioEventLogging
  extend ActiveSupport::Concern

  private

  def log_scenario_event(event)
    scenario = @automation_scenario
    logger.info(
      "Scenario #{event}: scenario=#{scenario.id} " \
      "#{scenario.owner_type.downcase}=#{scenario.owner_id} " \
      "ip=#{request.remote_ip}"
    )
  end
end
