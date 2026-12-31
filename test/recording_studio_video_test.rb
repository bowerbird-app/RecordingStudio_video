# frozen_string_literal: true

require "test_helper"

class RecordingStudioVideoTest < Minitest::Test
  def test_version_matches_release
    assert_equal "0.8.0", ::RecordingStudioVideo::VERSION
    changelog = File.read(File.expand_path("../CHANGELOG.md", __dir__))
    notes = changelog[changelog.index("## [0.8.0]")...changelog.index("## [0.7.2]")]
    assert_includes notes, "v7.17.0"
    assert_includes notes, "v0.5.42"
    assert_includes notes, "v0.71.0"
    assert_includes notes, "v1.33.0"
    assert_includes notes, "v0.22.1"
    assert_includes notes, "v1.3.4"
    assert_includes notes, "v0.9.0"
    assert_includes notes, "v6.1.1"
    assert_includes notes, "Runtime of this gem does not change"
    assert_includes notes, "No migration"
    assert_includes changelog, "[0.8.0]: https://github.com/bowerbird-app/RecordingStudio_video/compare/v0.7.2...v0.8.0"
    assert_includes changelog, "[Unreleased]: https://github.com/bowerbird-app/RecordingStudio_video/compare/v0.8.0...HEAD"

    notes = changelog[changelog.index("## [0.7.2]")...changelog.index("## [0.7.1]")]
    assert_includes notes, "v1.31.0"
    assert_includes notes, "output_keys"
    assert_includes notes, "No migration"
    assert_includes changelog, "[0.7.2]: https://github.com/bowerbird-app/RecordingStudio_video/compare/v0.7.1...v0.7.2"

    notes = changelog[changelog.index("## [0.7.1]")...changelog.index("## [0.7.0]")]
    assert_includes notes, "errors.full_messages"
    assert_includes notes, "recording_studio_video_test"
    assert_includes notes, "YouTube and Vimeo"
    assert_includes changelog, "[0.7.1]: https://github.com/bowerbird-app/RecordingStudio_video/compare/v0.7.0...v0.7.1"

    notes = changelog[changelog.index("## [0.7.0]")...changelog.index("## [0.6.5]")]
    assert_includes notes, "v7.8.0"
    assert_includes notes, "v0.2.0"
    assert_includes notes, "v0.56.0"
    assert_includes notes, "v1.19.0"
    assert_includes notes, "MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not"
    assert_includes notes, "flat_pack 0.2.0 is supported"
    assert_includes notes, "must remove the manual `flat_pack/heroicons` importmap pin"
    assert_includes notes, "any `flat-pack--icon` controller registration"
    assert_includes changelog, "[0.7.0]: https://github.com/bowerbird-app/RecordingStudio_video/compare/v0.6.5...v0.7.0"

    notes = changelog[changelog.index("## [0.6.5]")...changelog.index("## [0.6.4]")]
    assert_includes notes, "auto_capability_actions: false"
    assert_includes notes, "Trash, Restore, Purge, and List trash bin"
    assert_includes changelog, "[0.6.5]: https://github.com/bowerbird-app/RecordingStudio_video/compare/v0.6.4...v0.6.5"

    notes = changelog[changelog.index("## [0.6.4]")...changelog.index("## [0.6.3]")]

    assert_includes notes, "v7.7.1"
    assert_includes notes, "v0.54.1"
    assert_includes notes, "v1.16.0"
    assert_includes notes, "shared: {}"
    assert_includes notes, "MUST run"
    assert_includes notes, "20261117200000_replace_recording_studio_recordings_root_index"
    assert_includes changelog, "[0.6.4]: https://github.com/bowerbird-app/RecordingStudio_video/compare/v0.6.3...v0.6.4"
  end

  def test_engine_exists
    assert_kind_of Class, ::RecordingStudioVideo::Engine
  end

  def test_gemspec_requires_recording_studio_7
    gemspec = File.read(File.expand_path("../recording_studio_video.gemspec", __dir__))

    assert_includes gemspec, 'spec.add_dependency "recording_studio", ">= 7.0", "< 8.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_external_embed", ">= 0.6.0"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio_external_embed", "~> 0.1.1"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio_external_embed", ">= 0.1.1"'
    assert_includes gemspec, 'spec.add_dependency "flat_pack", ">= 0.1.341"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio", ">= 6.3.0"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio", ">= 6.1.0"'
    refute_includes gemspec, 'spec.add_dependency "flat_pack", ">= 0.1.331"'
    assert_includes gemspec, "https://github.com/bowerbird-app/RecordingStudio_video"
  end

  def test_gemspec_excludes_cursor_config
    spec = Gem::Specification.load(File.expand_path("../recording_studio_video.gemspec", __dir__))
    cursor_files = spec.files.select { |path| path == ".cursor" || path.split("/").include?(".cursor") }

    assert_empty cursor_files, "gemspec must not package .cursor/ (got #{cursor_files.inspect})"
  end

  def test_cursor_environment_is_repo_managed_without_snapshot
    path = File.expand_path("../.cursor/environment.json", __dir__)
    json = JSON.parse(File.read(path))

    assert_equal "recording-studio-gem-template", json["name"]
    assert_equal ".cursor/install.sh", json["install"]
    assert_equal ".cursor/start.sh", json["start"]
    refute json.key?("snapshot"), "snapshot pins a Personal build and skips install"
    refute json.key?("agentCanUpdateSnapshot")
  end

  def test_cursor_install_still_fetches_skills
    install_script = File.read(File.expand_path("../.cursor/install.sh", __dir__))

    assert_includes install_script, "fetch-skills.sh"
  end

  def test_dummy_gemfile_pins_recording_studio_7_and_flatpack_ref
    gemfile = File.read(File.expand_path("dummy/Gemfile", __dir__))

    root_gemfile = File.read(File.expand_path("../Gemfile", __dir__))

    recording_studio_pin = 'gem "recording_studio", "~> 7.17", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    flatpack_pin = 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes gemfile, recording_studio_pin
    assert_includes root_gemfile, recording_studio_pin
    assert_includes root_gemfile, 'github: "bowerbird-app/RecordingStudio_external_embed", tag: "v0.10.0"'
    assert_includes root_gemfile, flatpack_pin
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes root_gemfile, 'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.3.4", require: false'
    assert_includes root_gemfile, 'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.3.4", require: false'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.22.1"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_cache", tag: "v0.11.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.9.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_icons", tag: "v0.6.0", require: false'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_moveable", tag: "v6.1.1", require: false'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_api", tag: "v1.33.0", require: false'
    assert_includes root_gemfile, 'github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.22.1"'
    assert_includes root_gemfile, 'github: "bowerbird-app/RecordingStudio_cache", tag: "v0.11.0"'
    assert_includes root_gemfile, 'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"'
    assert_includes gemfile, flatpack_pin
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_external_embed", tag: "v0.10.0"'
    importmap = File.read(File.expand_path("dummy/config/importmap.rb", __dir__))
    install_page = File.read(File.expand_path("dummy/install_page.html", __dir__))
    refute_includes importmap, "flat_pack/heroicons"
    refute_includes install_page, "flat_pack/heroicons"
    refute_includes install_page, "icon_controller"
    refute_includes install_page, "flat-pack--icon"
    api_config = File.read(File.expand_path("dummy/config/recording_studio_api.yml", __dir__))
    assert_includes api_config, "shared:"
    assert_includes api_config, "root_type: Workspace"
    upgrading = File.read(File.expand_path("../UPGRADING.md", __dir__))
    assert_includes upgrading, "MUST run"
    %w[
      20261116120000_add_recording_studio_events_timeline_index
      20261116230000_add_recording_studio_recordings_root_type_creation_index
      20261117120000_enforce_recording_studio_recording_root_invariant
      20261117200000_replace_recording_studio_recordings_root_index
    ].each do |migration|
      assert_includes upgrading, migration
      copied = Dir.glob(File.expand_path("dummy/db/migrate/*#{migration}*", __dir__))
      assert_empty copied, "dummy must not copy #{migration}"
    end
    refute_includes gemfile, 'tag: "v6.7.0"'
    refute_includes root_gemfile, 'tag: "v6.7.0"'
    refute_includes gemfile, 'tag: "v0.2.2"'
    refute_includes gemfile, 'tag: "v0.31.0"'
    refute_includes gemfile, 'tag: "v0.14.0"'
    refute_includes gemfile, 'tag: "v0.15.0"'
    refute_includes gemfile, 'tag: "v0.16.1"'
    refute_includes root_gemfile, 'tag: "v0.16.1"'
    refute_includes gemfile, 'tag: "v4.7.0"'
    refute_includes root_gemfile, 'tag: "v4.7.0"'
    refute_includes gemfile, 'tag: "v0.1.198"'
    refute_includes gemfile, "recording_studio/v3.0.0"
    refute_includes gemfile, 'tag: "v4.6.0"'
    refute_includes gemfile, 'tag: "v4.5.0"'
    refute_includes gemfile, 'tag: "v4.2.2"'
    refute_includes gemfile, 'tag: "v4.2.1"'
    refute_includes gemfile, 'tag: "v4.2.0"'
    refute_includes gemfile, 'tag: "v7.3.0"'
    refute_includes root_gemfile, 'tag: "v7.3.0"'
    refute_includes gemfile, 'tag: "v0.45.1"'
    refute_includes gemfile, 'tag: "v1.0.0"'
    refute_includes gemfile, 'tag: "v0.8.2"'
    refute_includes gemfile, 'tag: "v0.4.0"'
    refute_includes gemfile, 'tag: "v7.4.0"'
    refute_includes root_gemfile, 'tag: "v7.4.0"'
    refute_includes gemfile, 'tag: "v0.46.0"'
    refute_includes gemfile, 'tag: "v1.0.1"'
    refute_includes gemfile, 'tag: "v0.1.377"'
    refute_includes gemfile, 'tag: "v0.9.1"'
    refute_includes gemfile, 'tag: "v0.4.1"'
    refute_includes gemfile, 'tag: "v6.0.0"'
    refute_includes gemfile, 'tag: "v1.3.0"'
    refute_includes gemfile, 'tag: "v0.5.0"'
    refute_includes gemfile, 'tag: "v6.0.3"'
    refute_includes gemfile, 'tag: "v1.31.0"'
    refute_includes gemfile, 'tag: "v7.8.0"'
    refute_includes root_gemfile, 'tag: "v7.8.0"'
    refute_includes gemfile, 'tag: "v0.2.0"'
    refute_includes root_gemfile, 'tag: "v0.2.0"'
    refute_includes gemfile, 'tag: "v0.56.0"'
    refute_includes gemfile, 'tag: "v1.2.3"'
    refute_includes gemfile, 'tag: "v0.7.3"'
    refute_includes gemfile, 'tag: "v0.17.0"'
    refute_includes gemfile, 'tag: "v0.17.1"'
    refute_includes gemfile, 'tag: "v0.11.5"'
    refute_includes gemfile, 'tag: "v0.5.1"'
    refute_includes gemfile, 'tag: "v0.10.1"'
    refute_includes gemfile, 'tag: "v0.1.177"'
    refute_includes gemfile, 'tag: "v0.1.133"'
    refute_includes gemfile, 'tag: "0.3.1"'
    refute_includes gemfile, 'tag: "v7.0.0"'
    refute_includes root_gemfile, 'tag: "v7.0.0"'
    refute_includes gemfile, 'tag: "v0.43.1"'
    refute_includes gemfile, 'tag: "v0.6.3"'
    refute_includes gemfile, 'tag: "v0.7.4"'
    refute_includes gemfile, 'tag: "v0.2.1"'
    refute_includes gemfile, 'tag: "v4.1.1"'
    refute_includes gemfile, 'tag: "v0.15.1"'
    refute_includes gemfile, 'tag: "v0.1.356"'
    refute_includes gemfile, 'tag: "v0.23.4"'
  end

  def test_dummy_schema_includes_accessible_depends_on_recording_id
    schema = File.read(File.expand_path("dummy/db/schema.rb", __dir__))
    migration = File.read(
      File.expand_path(
        "dummy/db/migrate/20260911024811_add_depends_on_recording_id_to_recording_studio_accesses.rb",
        __dir__
      )
    )

    assert_includes schema, 't.uuid "depends_on_recording_id"'
    assert_includes schema, "index_recording_studio_accesses_on_depends_on_recording_id"
    assert_includes migration, "add_column :recording_studio_accesses, :depends_on_recording_id, :uuid"
    assert_includes schema, 'create_table "recording_studio_access_invitations"'
    assert_includes schema, "idx_rs_access_invitations_token_digest"
    invitation_migration = File.read(
      File.expand_path(
        "dummy/db/migrate/20261001000011_create_recording_studio_access_invitations.rb",
        __dir__
      )
    )
    assert_includes invitation_migration, "create_table :recording_studio_access_invitations"
    assert_includes schema, 't.string "role", default: "view", null: false'
    role_migration = Dir.glob(
      File.expand_path(
        "dummy/db/migrate/*_change_recording_studio_accesses_role_to_string.rb",
        __dir__
      )
    ).first
    assert role_migration, "expected accessible role-to-string migration in dummy"
    assert_includes File.read(role_migration), "change_column :recording_studio_accesses, :role, :string"
    assert_includes schema, 'create_table "recording_studio_access_constraints"'
    assert_includes schema, 'create_table "recording_studio_access_rules"'
    constraint_migration = Dir.glob(
      File.expand_path(
        "dummy/db/migrate/*_create_recording_studio_access_constraints.rb",
        __dir__
      )
    ).first
    rule_migration = Dir.glob(
      File.expand_path(
        "dummy/db/migrate/*_create_recording_studio_access_rules.rb",
        __dir__
      )
    ).first
    assert constraint_migration, "expected accessible access_constraints migration in dummy"
    assert rule_migration, "expected accessible access_rules migration in dummy"
    assert_includes File.read(constraint_migration), "create_table :recording_studio_access_constraints"
    assert_includes File.read(rule_migration), "create_table :recording_studio_access_rules"
    assert_includes schema, 't.uuid "root_recording_id", null: false'
    assert_includes schema, "index_rs_events_on_root_and_timeline"
    events_migration = File.read(
      File.expand_path(
        "dummy/db/migrate/20261114090000_add_root_recording_id_to_recording_studio_events.recording_studio.rb",
        __dir__
      )
    )
    assert_includes events_migration, "add_column :recording_studio_events, :root_recording_id, :uuid"
  end

  def test_template_does_not_ship_copied_core_hooks_or_base_service
    refute File.exist?(File.expand_path("../lib/recording_studio_video/hooks.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_video/services/base_service.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_video/services/example_service.rb", __dir__))
  end

  def test_api_source_fully_qualifies_video_and_recording_studio_api
    source = File.read(File.expand_path("../lib/recording_studio_video/api.rb", __dir__))
    without_qualified = source.gsub("::RecordingStudioVideo::Video", "").gsub("::RecordingStudioApi", "")

    refute_match(/\bVideo\b/, without_qualified)
    refute_includes source, "tags:"
    refute_match(/\bRecordingStudioApi\b/, without_qualified)
    assert_includes source, "::RecordingStudioVideo::Video"
    assert_includes source, "::RecordingStudioApi"
  end

  def test_helper_source_fully_qualifies_video
    source = File.read(File.expand_path("../lib/recording_studio_video/helper.rb", __dir__))
    without_qualified = source.gsub("::RecordingStudioVideo::Video", "")

    refute_match(/\bVideo\b/, without_qualified)
    assert_includes source, "::RecordingStudioVideo::Video"
  end

  def test_after_initialize_initializer_does_not_call_register_integrations
    source = File.read(File.expand_path("../lib/recording_studio_video/engine.rb", __dir__))
    after_initialize = source[/initializer "recording_studio_video.after_initialize".*?^    end/m]
    prepare = source[/initializer "recording_studio_video.prepare".*?^    end/m]

    refute_includes after_initialize, "register_integrations!"
    assert_includes prepare, "register_integrations!"
    assert_includes prepare, "to_prepare"
  end

  def test_example_capability_wraps_include_for_and_is_not_enabled_globally
    source = File.read(File.expand_path("../lib/recording_studio_video/capabilities/example.rb", __dir__))

    assert_includes source, "def self.to(**)"
    assert_includes source, "RecordingStudio::Capabilities.include_for(:example, **)"
    refute_includes source, "enable_capability"
    refute_includes source, "set_capability_options"
    refute RecordingStudio.capability_enabled?(:example, for: "Folder")
    refute RecordingStudio.capability_enabled?(:example, for: "Page")
    assert_empty RecordingStudio.configuration.enabled_recordable_types_for(:example)
  end

  def test_dummy_app_uses_recording_studio_default_layout
    application_controller_path = File.expand_path("dummy/app/controllers/application_controller.rb", __dir__)
    controller_source = File.read(application_controller_path)
    engine_controller = File.read(
      File.expand_path("../app/controllers/recording_studio_video/application_controller.rb", __dir__)
    )
    configuration = File.read(File.expand_path("../lib/recording_studio_video/configuration.rb", __dir__))

    assert_includes engine_controller, "recording_studio_layout { RecordingStudioVideo.configuration.layout }"
    refute_includes engine_controller, "UsesDefaultLayout"
    refute_includes engine_controller, '"recording_studio/default_layout"'
    assert_includes configuration, "RecordingStudio::Layout.accept(value)"
    assert_includes controller_source, "recording_studio_layout"
    assert_includes controller_source, '"application" if devise_controller?'
    assert_includes controller_source, "RecordingStudioAccessible::ControllerAuth"
    assert_includes controller_source, "recording_studio_auth"
    assert_includes controller_source, "require_accessible_recording!"
    assert_includes controller_source, "def application_layout"
    assert_includes controller_source, "recording_studio_resolved_layout"
    refute_includes controller_source, "UsesDefaultLayout"
    refute_includes controller_source, '"recording_studio/default_layout"'
    refute_includes controller_source, "flat_pack_sidebar"
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack_sidebar.html.erb", __dir__))
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack/_sidebar.html.erb", __dir__))
  end

  def test_dummy_login_layout_keeps_flatpack_assets_without_tight_main_offset
    application_layout = File.read(File.expand_path("dummy/app/views/layouts/application.html.erb", __dir__))

    assert_includes application_layout, '<html data-theme="rounded">'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/variables"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/application"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/rich_text"'
    assert_includes application_layout, "javascript_importmap_tags"
    assert_includes application_layout, "min-h-screen"
    refute_includes application_layout, "mt-28"
    refute_includes application_layout, "flat_pack_sidebar"
  end

  def test_dummy_tailwind_keeps_flatpack_theme_selection_in_flatpack
    tailwind_source = File.read(File.expand_path("dummy/app/assets/tailwind/application.css", __dir__))

    assert_includes tailwind_source, "../../../vendor/engines/flat_pack/app/components"
    assert_includes tailwind_source, "../../../vendor/engines/recording_studio/app/views"
    refute_includes tailwind_source, "vendor/bundle/**/flatpack/app/components"
    refute_includes tailwind_source, "recordingstudio-*"
    refute_includes tailwind_source, "@theme"
    refute_includes tailwind_source, ":root {"
    refute_includes tailwind_source, "--color-fp-primary"

    head_partial = File.read(
      File.expand_path("dummy/app/views/recording_studio/_default_layout_head.html.erb", __dir__)
    )
    assert_includes head_partial, 'stylesheet_link_tag "flat_pack/application"'

    rake_task = File.read(File.expand_path("dummy/lib/tasks/tailwindcss.rake", __dir__))
    assert_includes rake_task, "FlatPack::Engine.root"
    assert_includes rake_task, "RecordingStudio::Engine.root"
    assert_includes rake_task, "tailwindcss:link_engine_sources"
  end

  def test_recording_studio_keeps_strict_recordable_declarations_enabled
    initializer_path = File.expand_path("dummy/config/initializers/recording_studio.rb", __dir__)
    initializer_source = File.read(initializer_path)

    assert_includes initializer_source, "config.require_recordable_declarations = true"
    assert_includes initializer_source,
                    "config.recordable_types = [ \"Workspace\", \"Folder\", \"Page\", \"RecordingStudioVideo::Video\" ]"
    assert_includes initializer_source, "config.authorize_write"
    assert_includes initializer_source, "if root_recording.nil?"
    assert_includes initializer_source, "actor.present?"
    assert_includes initializer_source, "RecordingStudioAccessible.authorized?"
    assert_includes initializer_source, "recordable.is_a?(RecordingStudio::Access)"
    refute_includes initializer_source, "allow_unauthorized_writes"
    refute_includes initializer_source, "target = recording || parent_recording || root_recording"
    refute_includes initializer_source, "config.include_children"
    refute_includes initializer_source, "config.features."
    refute_includes initializer_source, "v3"
  end

  def test_dummy_readme_explains_dummy_app_purpose
    readme_path = File.expand_path("dummy/README.md", __dir__)
    readme_source = File.read(readme_path)

    assert_includes readme_source, "This Rails app exists to validate the Recording Studio addon template"
    assert_includes readme_source, "/recording_studio"
    assert_includes readme_source, "redirects to `/`"
    refute_includes readme_source, "flat_pack_sidebar"
  end

  def test_product_readme_documents_video_without_pointing_at_the_template_guide
    readme = File.read(File.expand_path("../README.md", __dir__))

    assert_includes readme, "recording_studio_video_fields"
    assert_includes readme, "recording_studio_video_player"
    assert_includes readme, "Videos.to"
    assert_includes readme, "parent_recording:"
    assert_includes readme, "must be a supported video URL"
    assert_includes readme, "YouTube and Vimeo"
    assert_includes readme, "Url is not from a supported provider"
    assert_includes readme, "RecordingStudioVideo::Video"
    assert_includes readme, "auto_capability_actions: false"
    assert_includes readme, "capability actions are not auto-registered"
    refute_includes readme, "docs/gem_template"
    refute_includes readme, "v3 declarations"
    refute_includes readme, "RecordingStudio v3"
    refute_includes readme, "ExampleService"
    refute_includes readme, "recording_studio/v3.0.0"
  end

  def test_video_fields_partial_uses_flatpack_stack
    fields_source = File.read(File.expand_path("../app/views/recording_studio_video/_fields.html.erb", __dir__))

    assert_includes fields_source, "FlatPack::Stack::Component.new"
    refute_includes fields_source, "flex flex-col gap-4"
  end

  def test_dummy_home_page_lists_videos_for_a_workspace
    view_source = File.read(File.expand_path("dummy/app/views/videos/index.html.erb", __dir__))
    form_source = File.read(File.expand_path("dummy/app/views/videos/_form.html.erb", __dir__))

    videos_controller = File.read(File.expand_path("dummy/app/controllers/videos_controller.rb", __dir__))
    assert_includes videos_controller, "accessible_workspace_roots(role: :view)"
    assert_includes videos_controller, "require_accessible_recording!(recording, role: :edit)"
    refute_includes videos_controller, "Workspace.order(:name)"

    assert_includes view_source, "dummy_page_nav"
    assert_includes view_source, "recording_studio_video_player"
    assert_includes view_source, "FlatPack::Button::Component"
    assert_includes view_source, "FlatPack::Stack::Component.new(gap: :lg"
    assert_includes view_source, "FlatPack::Stack::Component.new(gap: :md)"
    refute_includes view_source, "flex w-full flex-col gap-8"
    refute_includes view_source, 'class="flex flex-col gap-4"'
    helper_source = File.read(File.expand_path("dummy/app/helpers/application_helper.rb", __dir__))
    assert_includes helper_source, "with_back"
    refute_includes helper_source, "back_href:"
    refute File.exist?(File.expand_path("dummy/config/initializers/flat_pack_legacy_kwargs.rb", __dir__))
    refute File.exist?(File.expand_path("../UPDATE_SUMMARY.md", __dir__))
    refute File.exist?(File.expand_path("../MIGRATION_NOTES.md", __dir__))
    refute Dir.exist?(File.expand_path("../docs/gem_template", __dir__))

    dummy_boot = File.read(File.expand_path("dummy/config/boot.rb", __dir__))
    refute_includes File.read(File.expand_path("../Gemfile", __dir__)),
                    "test/support/widen_recording_studio_requirement"
    refute_includes dummy_boot, "widen_recording_studio_requirement"
    refute File.exist?(File.expand_path("support/widen_recording_studio_requirement.rb", __dir__))

    assert_includes form_source, "recording_studio_video_fields"
    assert_includes form_source, "FlatPack::Stack::Component.new(gap: :md)"
    assert_includes form_source, "FlatPack::ButtonGroup::Component.new(variant: :outlined, collapse: false)"
    refute_includes form_source, "FlatPack::Cluster::Component"
    assert_includes form_source, 'text: "Cancel"'
    assert_includes form_source, 'text: "Save"'
    refute_includes form_source, 'class="mt-4"'
    refute_includes form_source, "mt-4 flex justify-start gap-3"
    refute_includes view_source, "Template Demo"
    refute_includes view_source, "recordable type"
    refute_includes form_source, "recordable type"
  end

  def test_dummy_docs_pages_use_minimal_flatpack_documentation_components
    docs_view_paths = Dir[File.expand_path("dummy/app/views/docs/*.html.erb", __dir__)].reject do |view_path|
      File.basename(view_path).start_with?("_")
    end
    refute_empty docs_view_paths

    docs_view_paths.each do |view_path|
      view_source = File.read(view_path)

      assert_includes view_source, "dummy_page_nav"
      assert_includes view_source, "title:"
      refute_includes view_source, "FlatPack::PageTitle::Component"
      refute_includes view_source, "FlatPack::Card::Component"
      refute_includes view_source, "FlatPack::Breadcrumb::Component"
    end

    methods_view = File.read(File.expand_path("dummy/app/views/docs/methods.html.erb", __dir__))
    assert_includes methods_view, "FlatPack::SectionTitle::Component"
    assert_includes methods_view, "FlatPack::CodeBlock::Component"

    gem_views_view = File.read(File.expand_path("dummy/app/views/docs/gem_views.html.erb", __dir__))
    assert_includes gem_views_view, "FlatPack::Table::Component"
    refute_includes gem_views_view, "FlatPack::List::Component"

    recordable_types_view = File.read(File.expand_path("dummy/app/views/docs/recordable_types.html.erb", __dir__))
    assert_includes recordable_types_view, "FlatPack::List::Component"
    refute_includes recordable_types_view, "v3 parent/root"

    recordings_tree_view = File.read(File.expand_path("dummy/app/views/docs/recordings_tree.html.erb", __dir__))
    assert_includes recordings_tree_view, "FlatPack::Tree::Component"
    refute_includes recordings_tree_view, "Current structure"
    refute_includes recordings_tree_view, "This tree is generated from RecordingStudio::Recording records"
  end

  def test_dummy_recordings_tree_view_omits_structure_section_copy
    recordings_tree_view = File.read(File.expand_path("dummy/app/views/docs/recordings_tree.html.erb", __dir__))

    assert_includes recordings_tree_view, 'title: "Recordings tree"'
    assert_includes recordings_tree_view, "FlatPack::Tree::Component"
    recording_tree_partial = File.read(File.expand_path("dummy/app/views/docs/_recording_tree_node.html.erb", __dir__))
    assert_includes recording_tree_partial, "parent_builder.node"
    refute_includes recordings_tree_view, "Current structure"
    refute_includes recordings_tree_view, "This tree is generated from RecordingStudio::Recording records"
  end

  def test_engine_does_not_ship_a_home_view
    view_path = File.expand_path("../app/views/recording_studio_video/home/index.html.erb", __dir__)

    refute File.exist?(view_path)
  end
end
