# frozen_string_literal: true

require "test_helper"

# The dummy loads RecordingStudioApi only when RECORDING_STUDIO_VIDEO_LOAD_API=1.
# The suite process leaves that unset, so this file spawns the real request
# under that env. assert_output_schema then checks the JSON the API returned.
if ENV["RECORDING_STUDIO_VIDEO_LOAD_API"] == "1"
  require "recording_studio_api/test_helpers"

  class VideoApiOutputSchemaTest < ActionDispatch::IntegrationTest
    include RecordingStudioApi::TestHelpers

    YOUTUBE_URL = "https://www.youtube.com/watch?v=jNQXAC9IVRw"

    setup do
      migrate_api_tables!
      quiet_rate_limits!
      RecordingStudio.enable_capability(:api_access_point, on: "Workspace")
      @user = User.find_or_create_by!(email: "video-api-schema@example.com") do |user|
        user.password = "Password"
        user.password_confirmation = "Password"
      end
      Current.actor = @user
      workspace = Workspace.create!(name: "Video API #{SecureRandom.hex(4)}")
      @root = RecordingStudio.create_root_recording!(workspace, actor: @user)
      grant_dummy_owner!(@root, actor: @user)
      @token = issue_token!
    end

    test "show index create update and count match the declared output schema" do
      post collection_path, params: {
        parent_id: @root.id,
        title: "Clip",
        url: YOUTUBE_URL,
        description: "A clip"
      }, headers: authorization_headers, as: :json
      assert_response :created
      assert_output_schema("RecordingStudioVideo::Video", :create)
      created_id = JSON.parse(response.body).fetch("id")

      get "#{collection_path}/#{created_id}", headers: authorization_headers, as: :json
      assert_response :success
      assert_output_schema("RecordingStudioVideo::Video", :show)

      get collection_path, headers: authorization_headers, as: :json
      assert_response :success
      assert_output_schema("RecordingStudioVideo::Video", :index)

      get collection_path, params: { count: "true" }, headers: authorization_headers, as: :json
      assert_response :success
      assert_output_schema("RecordingStudioVideo::Video", :index, count: true)

      patch "#{collection_path}/#{created_id}", params: { title: "Renamed clip" }, headers: authorization_headers, as: :json
      assert_response :success
      assert_output_schema("RecordingStudioVideo::Video", :update)
    end

    private

    def collection_path
      "/recording_studio_api/api/v1/videos"
    end

    def authorization_headers
      { "Authorization" => "Bearer #{@token}" }
    end

    def quiet_rate_limits!
      configuration = RecordingStudioApi.configuration
      configuration.rate_limit_oauth_enabled = false
      configuration.rate_limit_api_pre_auth_enabled = false
      configuration.rate_limit_api_failed_auth_enabled = false
      configuration.rate_limit_api_enabled = false
      configuration.rate_limit_fail_closed = false
    end

    def issue_token!
      provision = RecordingStudioApi::Services::ProvisionApiClient.call(
        access_point_recording: @root,
        manager_actor: @user,
        role: :edit,
        name: "Video schema"
      )
      raise provision.error.to_s unless provision.success?

      issued = RecordingStudioApi::Services::IssueOauthAccessToken.call(
        grant_type: "client_credentials",
        client_id: provision.value.fetch(:credential).oauth_client_id,
        client_secret: provision.value.fetch(:token)
      )
      raise issued.error.to_s unless issued.success?

      issued.value.fetch(:access_token)
    end

    def migrate_api_tables!
      return if ActiveRecord::Base.connection.table_exists?(:recording_studio_api_api_clients)

      path = RecordingStudioApi::Engine.root.join("db/migrate").to_s
      ActiveRecord::MigrationContext.new(path).migrate
      ActiveRecord::Base.connection.schema_cache.clear!
      ActiveRecord::Base.connection.tables
    end
  end
else
  class VideoApiOutputSchemaTest < ActiveSupport::TestCase
    REPO_ROOT = File.expand_path("../../../..", __dir__)
    DUMMY_ROOT = File.expand_path("../..", __dir__)
    DUMMY_GEMFILE = File.join(REPO_ROOT, "test/dummy/Gemfile")

    test "show index create update and count match the declared output schema" do
      output = IO.popen(
        {
          "RECORDING_STUDIO_VIDEO_LOAD_API" => "1",
          "BUNDLE_GEMFILE" => DUMMY_GEMFILE
        },
        [
          "bundle", "exec", File.join(DUMMY_ROOT, "bin/rails"), "test",
          "test/integration/video_api_output_schema_test.rb"
        ],
        chdir: DUMMY_ROOT,
        err: %i[child out]
      ) { |io| io.read }

      assert_predicate $?, :success?, output
    end
  end
end
