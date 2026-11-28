module API
  module V1
    class AutomationScenariosController < API::V1::ApplicationController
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
        head :ok
      end

      def archive
        @automation_scenario.archive!

        render json: @automation_scenario
      end

      def unarchive
        @automation_scenario.unarchive!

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

      def find_automation_scenario
        @automation_scenario =
          current_member.automation_scenarios.find params[:id]
      end

      def scenarios_for_index
        scenarios = current_member.automation_scenarios
        archived = ActiveModel::Type::Boolean.new.cast(params[:archived])
        archived ? scenarios.archived : scenarios.active
      end

      def permitted_params
        params.permit(:name, :iteration_count)
      end
    end
  end
end
