class AutomationScenariosController < ApplicationController
  include ScenarioEventLogging

  # Notices name the scenario. The flash lives in the cookie-stored session
  # (4 KB) and names have no length limit, so the name is shortened.
  NOTICE_NAME_LENGTH = 60

  before_action :authenticate_user_or_visitor!
  before_action :set_scenario, only: %i[show update destroy archive unarchive]

  def index
    @automation_scenarios = owned_scenarios.active.order(:id)
    @archived_scenarios = owned_scenarios.archived.order(archived_at: :desc)
  end

  def create
    @automation_scenario = AutomationScenario.new creation_params
    @automation_scenario.owner = current_user_or_visitor
    @automation_scenario.save!

    redirect_to @automation_scenario
  end

  def show
    # show a new solution in the solutions list
    @automation_scenario.solutions.build
  end

  def update
    @automation_scenario.update! update_params
    # regardless of the result we redirect to the same page
    redirect_to @automation_scenario
  end

  def destroy
    @automation_scenario.destroy!
    log_scenario_event('deleted')
    redirect_to automation_scenarios_path,
                notice: scenario_notice('Deleted')
  end

  def archive
    @automation_scenario.archive!
    log_scenario_event('archived')
    redirect_to automation_scenarios_path,
                notice: scenario_notice('Archived')
  end

  def unarchive
    @automation_scenario.unarchive!
    log_scenario_event('unarchived')
    redirect_to automation_scenarios_path,
                notice: scenario_notice('Restored')
  end

  private

  def scenario_notice(verb)
    name = @automation_scenario.display_name.truncate(NOTICE_NAME_LENGTH)
    "#{verb} \"#{name}\"."
  end

  def owned_scenarios
    current_user_or_visitor.automation_scenarios
  end

  def creation_params
    params.require(:automation_scenario)
          .permit(:iteration_count, :name)
  end

  def update_params
    params.require(:automation_scenario).permit(
      :iteration_count, :name,
      solutions_attributes: %i[id initial_cost iteration_cost name]
    )
  end

  def set_scenario
    @automation_scenario = owned_scenarios.find(params[:id])
  end
end
