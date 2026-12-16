# frozen_string_literal: true

require "test_helper"

# Hosts that load RecordingStudioApi used to NameError at boot when this gem
# called register_integrations! from the after_initialize initializer before
# the main autoloader could resolve RecordingStudioVideo::Video. They worked
# around it with an early require and/or Object.const_set(:Video, ...).
#
# This subprocess boots the dummy with RECORDING_STUDIO_VIDEO_LOAD_API=1 so
# recording_studio_api is required in application.rb and registration happens
# on the real to_prepare path (not a hand-called register_integrations!).
# Moving registration back onto after_initialize makes this runner exit non-zero.
class VideoApiRegistrationBootTest < ActiveSupport::TestCase
  REPO_ROOT = File.expand_path("../../../..", __dir__)
  DUMMY_ROOT = File.expand_path("../..", __dir__)
  DUMMY_GEMFILE = File.join(REPO_ROOT, "test/dummy/Gemfile")

  test "rails runner boot registers Video via to_prepare with RecordingStudioApi loaded" do
    script = <<~'RUBY'
      begin
        puts "VIDEO_API_BOOT_RUNNER_START"
        raise "top-level Video must not exist" if Object.const_defined?(:Video, false)
        raise "RecordingStudioApi missing" unless defined?(::RecordingStudioApi)

        registration = RecordingStudioApi.recordable_registration_for("RecordingStudioVideo::Video")
        raise "Video not registered" unless registration
        unless registration.writable_attributes == %w[description title url]
          raise "bad writable: #{registration.writable_attributes.inspect}"
        end
        unless registration.output_keys.sort == %w[description title url]
          raise "bad output: #{registration.output_keys.inspect}"
        end
        expected_output = {
          "url" => { type: "string" },
          "title" => { type: "string", nullable: true },
          "description" => { type: "string", nullable: true }
        }
        unless registration.output_schema == expected_output
          raise "bad output schema: #{registration.output_schema.inspect}"
        end
        unless registration.fields.keys.sort == %w[canonical_url content_type provider]
          raise "bad fields: #{registration.fields.keys.inspect}"
        end
        registration.fields.each do |name, field|
          schema = { type: "string", nullable: true }
          raise "bad field schema #{name}: #{field.schema.inspect}" unless field.schema == schema
        end
        unless registration.openapi == {}
          raise "bad openapi: #{registration.openapi.inspect}"
        end

        require "recording_studio_trashable"
        RecordingStudioTrashable::Api.register!
        RecordingStudio.enable_capability(:trashable, on: "RecordingStudioVideo::Video")
        unless RecordingStudio.capability_enabled?(:trashable, for: "RecordingStudioVideo::Video")
          raise "trashable is not enabled on Video"
        end

        trash_actions = %w[trashable_trash trashable_restore trashable_purge trashable_list_trash_bin]
        trash_actions.each do |name|
          raise "trashable action #{name} is not registered" unless RecordingStudioApi.capability_action(name)
        end

        exposed = RecordingStudioApi.capability_actions_for("RecordingStudioVideo::Video").map { |action| action.name.to_s }
        leaked = trash_actions & exposed
        raise "trashable actions exposed: #{leaked.inspect}" unless leaked.empty?
        unless registration.auto_capability_actions == false
          raise "auto_capability_actions: #{registration.auto_capability_actions.inspect}"
        end
        unless registration.capability_actions.empty?
          raise "explicit capability actions: #{registration.capability_actions.inspect}"
        end

        RecordingStudioApi.configuration.validate!
        puts "VIDEO_API_BOOT_OK"
      ensure
        RecordingStudioApi.prepare_recordable_registries_for_reload! if defined?(::RecordingStudioApi)
        puts "VIDEO_API_BOOT_RUNNER_END"
      end
    RUBY

    puts "===== VIDEO_API_BOOT_SUBPROCESS_BEGIN ====="
    output = IO.popen(
      {
        "RECORDING_STUDIO_VIDEO_LOAD_API" => "1",
        "BUNDLE_GEMFILE" => DUMMY_GEMFILE
      },
      [ "bundle", "exec", File.join(DUMMY_ROOT, "bin/rails"), "runner", script ],
      chdir: DUMMY_ROOT,
      err: %i[child out]
    ) { |io| io.read }
    puts output
    puts "===== VIDEO_API_BOOT_SUBPROCESS_END status=#{$?.exitstatus} ====="

    assert_predicate $?, :success?, output
    assert_includes output, "VIDEO_API_BOOT_RUNNER_START"
    assert_includes output, "VIDEO_API_BOOT_OK"
    assert_includes output, "VIDEO_API_BOOT_RUNNER_END"
    refute Object.const_defined?(:Video, false)
    refute defined?(::RecordingStudioApi)
  end
end
