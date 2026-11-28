module API
  module V1
    class AutomationScenariosController < API::V1::ApplicationController
      include ScenarioEventLogging

      before_action :authenticate!
      before_action :find_automation_scenario,
                    only: %i[show update destroy archive unarchive
                             differences intersections]

      # Active scenarios by default; ?archived=true lists the archived ones.
      def index
        render json: scenarios_for_index
      end

      def create
        automation_scenario =
          current_member.automation_scenarios.create! permitted_params

        render json: automation_scenario, status: :created
      end

      def show
        render json: @automation_scenario
      end

      def update
        @automation_scenario.update! permitted_params

        render json: @automation_scenario
      end

      def destroy
        @automation_scenario.destroy!
        log_scenario_event('deleted')
        head :ok
      end

      def archive
        @automation_scenario.archive!
        log_scenario_event('archived')

        render json: @automation_scenario
      end

      def unarchive
        @automation_scenario.unarchive!
        log_scenario_event('unarchived')

        render json: @automation_scenario
      end

      def differences
        solutions_combinations =
          @automation_scenario.solutions_combinations

        render json: solutions_combinations,
               each_serializer: SolutionDifferenceSerializer
      end

      def intersections
        solutions_combinations =
          @automation_scenario.solutions_combinations

        render json: solutions_combinations,
               each_serializer: SolutionIntersectionSerializer
      end

      protected

      # Another member's scenario gets the same 404 as a missing id, but is
      # logged as NotOwnedError (a warning) so probing for ids stands out.
      def find_automation_scenario
        @automation_scenario =
          current_member.automation_scenarios.find_by(id: params[:id])
        return if @automation_scenario

        raise_scenario_not_found
      end

      def raise_scenario_not_found
        id = params[:id]
        missing = "automation_scenario=#{id} not found"
        raise ActiveRecord::RecordNotFound, missing unless AutomationScenario.exists?(id)

        raise NotOwnedError,
              "automation_scenario=#{id} is not owned by " \
              "#{current_member.class.name.downcase}=#{current_member.id} " \
              "ip=#{request.remote_ip}"
      end

      # Only the literal "true" asks for the archived list; anything else,
      # including an unrecognised value, gets the active one.
      def scenarios_for_index
        scenarios = current_member.automation_scenarios
        params[:archived].to_s == 'true' ? scenarios.archived : scenarios.active
      end

      def permitted_params
        params.permit(:name, :iteration_count)
      end
    end
  end
end
