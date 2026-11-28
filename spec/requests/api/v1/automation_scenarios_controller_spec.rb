require 'rails_helper'

RSpec.describe API::V1::AutomationScenariosController, type: :request do
  context 'when a user is not logged in' do
    describe '.index' do
      before { v1_get '/api/automation_scenarios' }

      it_behaves_like 'an unauthenticated api request'
    end

    describe '.create' do
      before do
        v1_post '/api/automation_scenarios',
                params: { name: 'test' }
      end

      it_behaves_like 'an unauthenticated api request'
    end

    context 'when working with a scenario' do
      let!(:automation_scenario) { create :automation_scenario }

      describe '.show' do
        before { v1_get "/api/automation_scenarios/#{automation_scenario.id}" }

        it_behaves_like 'an unauthenticated api request'
      end

      describe '.update' do
        before do
          v1_put  "/api/automation_scenarios/#{automation_scenario.id}",
                  params: { name: 'test' }
        end

        it_behaves_like 'an unauthenticated api request'
      end

      describe '.destroy' do
        before do
          v1_delete "/api/automation_scenarios/#{automation_scenario.id}"
        end

        it_behaves_like 'an unauthenticated api request'
      end

      describe '.archive' do
        before do
          v1_post "/api/automation_scenarios/#{automation_scenario.id}/archive"
        end

        it_behaves_like 'an unauthenticated api request'
      end

      describe '.unarchive' do
        before do
          v1_post(
            "/api/automation_scenarios/#{automation_scenario.id}/unarchive"
          )
        end

        it_behaves_like 'an unauthenticated api request'
      end
    end
  end

  shared_examples_for 'a correct automation scenario response' do
    let(:expected_status) { :ok }

    it 'returns scenario data' do
      expect(json_response.symbolize_keys).to include scenario_attributes
    end

    it { expect(response.headers['Access-Token']).to be_blank }
    it { expect(response).to have_http_status(expected_status) }
    it { expect(response).to match_json_schema('automation_scenario') }
  end

  shared_examples_for 'a correct automation scenario owner' do
    let!(:automation_scenario) { current_member.automation_scenarios.first }
    # How log lines name the caller: user=<id> or visitor=<id>.
    let(:owner_tag) { "#{current_member.class.name.downcase}=#{current_member.id}" }

    describe '.index' do
      before { v1_get '/api/automation_scenarios' }

      it { expect(json_response.size).to eq 1 }

      it 'returns scenario data' do
        expect(json_response.first.symbolize_keys).to include(
          id: automation_scenario.id,
          display_name: automation_scenario.display_name,
          iteration_count: automation_scenario.iteration_count
        )
      end

      it { expect(response.headers['Access-Token']).to be_blank }
      it { expect(response).to have_http_status(:ok) }
      it { expect(response).to match_json_schema('automation_scenarios') }
    end

    describe '.create' do
      before do
        v1_post '/api/automation_scenarios', params: {
          name: 'test', iteration_count: 20
        }
      end

      it_behaves_like 'a correct automation scenario response' do
        let(:expected_status) { :created }
        let(:scenario_attributes) do
          {
            display_name: 'test',
            iteration_count: 20
          }
        end
      end

      context 'when inspecting the automation scenario attributes' do
        subject(:created_automation_scenario) do
          AutomationScenario.find json_response['id']
        end

        its(:owner_id) { is_expected.to eq current_member.id }
        its(:owner_type) { is_expected.to eq current_member.class.name }
      end
    end

    context 'when working with a scenario' do
      let!(:automation_scenario) { current_member.automation_scenarios.first }

      describe '.show' do
        before { v1_get "/api/automation_scenarios/#{automation_scenario.id}" }

        it_behaves_like 'a correct automation scenario response' do
          let(:scenario_attributes) do
            {
              id: automation_scenario.id,
              display_name: automation_scenario.display_name,
              iteration_count: automation_scenario.iteration_count
            }
          end
        end
      end

      describe '.update' do
        before do
          v1_put  "/api/automation_scenarios/#{automation_scenario.id}",
                  params: { name: 'updated_name', iteration_count: 35 }
        end

        it_behaves_like 'a correct automation scenario response' do
          let(:scenario_attributes) do
            {
              id: automation_scenario.id,
              display_name: 'updated_name',
              iteration_count: 35
            }
          end
        end
      end

      describe '.destroy' do
        before do
          allow(Rails.logger).to receive(:info)
          v1_delete "/api/automation_scenarios/#{automation_scenario.id}"
        end

        it { expect(response.headers['Access-Token']).to be_blank }
        it { expect(response).to have_http_status(:ok) }
        it { expect(response.body).to be_blank }

        it 'logs the deletion by owner id' do
          expect(Rails.logger).to have_received(:info).with(
            "Scenario deleted: scenario=#{automation_scenario.id} " \
            "#{owner_tag} ip=127.0.0.1"
          )
        end
      end

      describe '.archive' do
        before do
          allow(Rails.logger).to receive(:info)
          v1_post "/api/automation_scenarios/#{automation_scenario.id}/archive"
        end

        it 'logs the archive by owner id' do
          expect(Rails.logger).to have_received(:info).with(
            "Scenario archived: scenario=#{automation_scenario.id} " \
            "#{owner_tag} ip=127.0.0.1"
          )
        end

        it 'does not log the scenario name' do
          expect(Rails.logger).not_to have_received(:info)
            .with(/#{Regexp.escape(automation_scenario.display_name)}/)
        end

        it_behaves_like 'a correct automation scenario response' do
          let(:scenario_attributes) do
            { id: automation_scenario.id, archived: true }
          end
        end

        it { expect(json_response['archived_at']).to be_present }
        it { expect(automation_scenario.reload).to be_archived }
      end

      describe '.unarchive' do
        before do
          automation_scenario.archive!
          allow(Rails.logger).to receive(:info)
          v1_post(
            "/api/automation_scenarios/#{automation_scenario.id}/unarchive"
          )
        end

        it 'logs the unarchive by owner id' do
          expect(Rails.logger).to have_received(:info).with(
            "Scenario unarchived: scenario=#{automation_scenario.id} " \
            "#{owner_tag} ip=127.0.0.1"
          )
        end

        it_behaves_like 'a correct automation scenario response' do
          let(:scenario_attributes) do
            { id: automation_scenario.id, archived: false, archived_at: nil }
          end
        end

        it { expect(automation_scenario.reload).not_to be_archived }
      end

      describe '.archive of another owner\'s scenario' do
        let(:other_scenario) { create :automation_scenario }

        before do
          allow(Rails.logger).to receive(:warn)
          v1_post "/api/automation_scenarios/#{other_scenario.id}/archive"
        end

        it { expect(response).to have_http_status(:not_found) }
        it { expect(response.body).to be_blank }
        it { expect(other_scenario.reload).not_to be_archived }

        it 'warns that the scenario is not the caller\'s' do
          expect(Rails.logger).to have_received(:warn).with(
            /NotOwnedError: automation_scenario=#{other_scenario.id} is not owned by #{owner_tag} ip=/
          )
        end
      end

      describe '.show of a missing scenario' do
        before do
          allow(Rails.logger).to receive(:info)
          v1_get '/api/automation_scenarios/0'
        end

        it { expect(response).to have_http_status(:not_found) }

        it 'logs the miss at info, not as a probe' do
          expect(Rails.logger).to have_received(:info)
            .with(/API 404: ActiveRecord::RecordNotFound: automation_scenario=0 not found/)
        end
      end

      describe '.index with an archived scenario' do
        let!(:archived_scenario) do
          create :automation_scenario, :archived, owner: current_member
        end

        it 'lists only active scenarios by default' do
          v1_get '/api/automation_scenarios'
          expect(json_response.pluck('id')).to eq [automation_scenario.id]
        end

        it 'lists only archived scenarios with archived=true' do
          v1_get '/api/automation_scenarios?archived=true'
          expect(json_response.pluck('id')).to eq [archived_scenario.id]
        end

        it 'matches the list schema with archived=true' do
          v1_get '/api/automation_scenarios?archived=true'
          expect(response).to match_json_schema('automation_scenarios')
        end

        it 'lists active scenarios with archived=false' do
          v1_get '/api/automation_scenarios?archived=false'
          expect(json_response.pluck('id')).to eq [automation_scenario.id]
        end

        it 'lists active scenarios for an unrecognised archived value' do
          v1_get '/api/automation_scenarios?archived=yes'
          expect(json_response.pluck('id')).to eq [automation_scenario.id]
        end
      end

      describe '.intersections' do
        # 10 + 10n = 90 + 2n at n = 10, cost 110: inside the scenario's
        # default 10 iterations.
        let!(:solution1) do
          create :solution, automation_scenario: automation_scenario,
                            initial_cost: 10, iteration_cost: 10
        end

        let!(:solution2) do
          create :solution, automation_scenario: automation_scenario,
                            initial_cost: 90, iteration_cost: 2
        end

        before do
          v1_get(
            "/api/automation_scenarios/#{automation_scenario.id}/intersections"
          )
        end

        it 'returns the break-even point' do
          expect(json_response.first.symbolize_keys).to include(
            solution1_id: solution1.id,
            solution2_id: solution2.id,
            intersection: [10.0, 110.0]
          )
        end

        it { expect(response).to have_http_status(:ok) }
        it { expect(response).to match_json_schema('solution_intersections') }
      end

      describe '.differences' do
        let!(:solution1) do
          create  :solution,
                  automation_scenario: automation_scenario,
                  initial_cost: 10,
                  iteration_cost: 20
        end

        let!(:solution2) do
          create :solution,
                 automation_scenario: automation_scenario,
                 initial_cost: 20,
                 iteration_cost: 5
        end

        before do
          v1_get(
            "/api/automation_scenarios/#{automation_scenario.id}/differences"
          )
        end

        it { expect(json_response.size).to eq 1 }

        it 'returns scenario data' do
          expect(json_response.first.symbolize_keys).to include(
            difference: 140,
            solution1_id: solution1.id,
            solution2_id: solution2.id
          )
        end

        it { expect(response.headers['Access-Token']).to be_blank }
        it { expect(response).to have_http_status(:ok) }
        it { expect(response).to match_json_schema('solution_differences') }
      end
    end
  end

  # rubocop:disable RSpec/LetSetup
  context 'when a user is logged in properly' do
    let!(:current_member) { v1_login_user }

    it_behaves_like 'a correct automation scenario owner'
  end

  context 'when a visitor is logged in properly' do
    let!(:current_member) { v1_login_visitor }

    it_behaves_like 'a correct automation scenario owner'
  end
  # rubocop:enable RSpec/LetSetup
end
