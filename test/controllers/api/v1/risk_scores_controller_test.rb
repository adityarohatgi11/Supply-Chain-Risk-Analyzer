require "test_helper"

class Api::V1::RiskScoresControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get api_v1_risk_scores_index_url
    assert_response :success
  end

  test "should get show" do
    get api_v1_risk_scores_show_url
    assert_response :success
  end
end
