# frozen_string_literal: true

ENV["RAILS_ENV"] = "test"
require_relative "test_helper"
require_relative "dummy/config/environment"

require "rails/test_help"
require_relative "support/dummy_accessible_grants"
require_relative "support/external_embed_http_stub"

ExternalEmbedHttpStub.install!

class VideoRecordableTest < ActiveSupport::TestCase
  include DummyAccessibleGrants

  YOUTUBE_URL = "https://www.youtube.com/watch?v=jNQXAC9IVRw"
  SHORT_URL = "https://youtu.be/jNQXAC9IVRw"
  CANONICAL_URL = "https://www.youtube.com/watch?v=jNQXAC9IVRw"

  test "declarations validate and video is not a root" do
    assert RecordingStudio.validate_recordable_declarations!

    declaration = RecordingStudio.recordable_declaration_for("RecordingStudioVideo::Video")

    refute declaration.root?
    refute declaration.allowed_parent_types_provided
    assert_equal "Video", declaration.label
    assert_equal "Videos", declaration.plural_label
    assert_raises(NameError) { RecordingStudioVideo::Playback }
    assert_equal "video", RecordingStudioVideo::Video.model_name.param_key
    assert_equal :"recording_studio_video/video", RecordingStudioVideo::Video.model_name.i18n_key
    assert_equal "RecordingStudioVideo::Video", RecordingStudioVideo::Video.name
  end

  test "a workspace that includes videos can record many videos in created_at order" do
    root = workspace_root
    refute_respond_to root, :record_video

    first = record_video(root, YOUTUBE_URL, title: "First")
    second = record_video(root, SHORT_URL, title: "Second")

    assert_equal [first, second], root.videos.to_a
    assert_equal root.videos.map(&:created_at).sort, root.videos.map(&:created_at)
  end

  test "video cannot be recorded under a type that did not include the capability" do
    root = workspace_root
    folder = record_child(Folder.new(name: unique_name("Docs")), root, root)

    error = assert_raises(RecordingStudio::InvalidParent) do
      root.record(RecordingStudioVideo::Video, parent_recording: folder) do |video|
        video.url = YOUTUBE_URL
      end
    end

    assert_equal "RecordingStudioVideo::Video cannot be recorded under Folder", error.message
  end

  test "video cannot be a root recording" do
    video = RecordingStudioVideo::Video.create!(url: YOUTUBE_URL, title: "Launch")

    assert_raises(RecordingStudio::RootNotAllowed) do
      RecordingStudio.root_recording_for(video)
    end
  end

  test "title url and description are stored from the entered text" do
    recording = record_video(
      workspace_root,
      "  #{SHORT_URL}  ",
      title: "  Me at the zoo  ",
      description: "  "
    )
    video = recording.recordable

    assert_equal "Me at the zoo", video.title
    assert_equal SHORT_URL, video.url
    assert_nil video.description
    assert_nil video.summary
    assert_equal "youtube", video.provider
    assert_equal CANONICAL_URL, video.canonical_url
    assert_equal "video", video.content_type
  end

  test "a blank url is invalid" do
    video = RecordingStudioVideo::Video.new(url: "  ")

    refute video.valid?
    assert_includes video.errors[:url], "can't be blank"
    assert_equal [{ error: :blank }], video.errors.details[:url]
  end

  test "an unsupported host is invalid with the external embed message" do
    video = RecordingStudioVideo::Video.new(url: "https://example.com/watch/123")

    refute video.valid?
    assert_equal ["is not from a supported provider"], video.errors[:url]
    assert_equal [{ error: :unsupported }], video.errors.details[:url]
    assert_equal ["Url is not from a supported provider"], video.errors.full_messages
  end

  test "a malformed youtube url is invalid with the external embed message" do
    video = RecordingStudioVideo::Video.new(url: "https://www.youtube.com/watch?v=short")

    refute video.valid?
    assert_equal ["is missing a valid id"], video.errors[:url]
    assert_equal [{ error: :malformed }], video.errors.details[:url]
    assert_equal ["Url is missing a valid id"], video.errors.full_messages
  end

  test "a url that cannot be parsed is invalid with the embed invalid reason" do
    video = RecordingStudioVideo::Video.new(url: "https://www.youtube.com:443/watch?v=jNQXAC9IVRw")

    refute video.valid?
    assert_equal ["can't be embedded"], video.errors[:url]
    assert_equal [{ error: :invalid }], video.errors.details[:url]
    assert_equal ["Url can't be embedded"], video.errors.full_messages
  end

  test "a vimeo url is valid through external embed" do
    video = RecordingStudioVideo::Video.new(url: "https://vimeo.com/123456", title: "Clip")

    assert video.valid?
    assert_equal "vimeo", video.provider
    assert_equal "video", video.content_type
  end

  test "a supported youtube url is valid" do
    video = RecordingStudioVideo::Video.new(
      title: "Launch",
      url: YOUTUBE_URL,
      description: "Teaser"
    )

    assert video.valid?
    assert_empty video.errors[:url]
  end

  test "a resolved non-video embed is invalid" do
    with_gem_english_backend do
      provider = gallery_image_provider(:gallery)
      video = RecordingStudioVideo::Video.new(url: "https://gallery.test/items/photo1")
      html = nil
      RecordingStudio::ExternalEmbed.with_providers(provider) do
        refute video.valid?
        html = VideoPlayerHelperTest::View.new.recording_studio_video_player(video)
      end

      assert_equal ["must be a supported video URL"], video.errors[:url]
      assert_equal [{ error: :enter_supported }], video.errors.details[:url]
      assert_equal ["Url must be a supported video URL"], video.errors.full_messages
      assert_equal "", html
      assert_predicate html, :html_safe?
    end
  end

  test "a resolved non-video embed uses dummy boot host enter_supported" do
    provider = gallery_image_provider(:gallery_host)
    video = RecordingStudioVideo::Video.new(url: "https://gallery.test/items/photo1")
    RecordingStudio::ExternalEmbed.with_providers(provider) do
      refute video.valid?
    end

    assert_equal ["HOST must be a supported video URL"], video.errors[:url]
    assert_equal [{ error: :enter_supported }], video.errors.details[:url]
    assert_equal ["Url HOST must be a supported video URL"], video.errors.full_messages
  end

  test "a resolved non-video embed carries translated details under french locale" do
    french = "Saisissez une URL vidéo prise en charge."
    with_french_enter_supported(french) do
      assert_not_video_details_under_locale(french)
    end
  end

  test "provider facts are derived and are not columns" do
    video = RecordingStudioVideo::Video.new(url: SHORT_URL)
    columns = RecordingStudioVideo::Video.column_names

    assert video.valid?
    assert_equal %w[created_at description id title url], columns.sort
    %w[provider external_id embed_url aspect_ratio canonical_url content_type updated_at].each do |name|
      refute_includes columns, name
    end
    assert_equal "youtube", video.provider
    assert_equal CANONICAL_URL, video.canonical_url
    assert_equal "video", video.content_type
  end

  test "api registration does nothing unless recording studio api is loaded" do
    refute defined?(::RecordingStudioApi)
    assert_nil RecordingStudioVideo::Api.register!
  end

  test "api registration resolves RecordingStudioVideo::Video without a top-level Video constant" do
    refute Object.const_defined?(:Video, false)

    real_video = RecordingStudioVideo::Video
    registered = nil
    with_unloaded_video_and_top_level_decoy(real_video) do |capture|
      registered = capture
      RecordingStudioVideo::Api.register!
    end

    assert_equal "RecordingStudioVideo::Video", registered[:name]
    assert_equal(
      {
        url: { type: "string" },
        title: { type: "string", nullable: true },
        description: { type: "string", nullable: true }
      },
      registered[:output_keys]
    )
    assert_equal real_video::WRITABLE, registered[:writable_attributes]
    assert_equal real_video::DERIVED, registered[:field_keys]
    assert_nil registered[:openapi_tags]
  end

  private

  def with_unloaded_video_and_top_level_decoy(real_video)
    capture = {}
    previous = save_top_level_api_and_video_constants
    install_unloaded_video_api_decoy(real_video, capture)
    yield capture
  ensure
    restore_unloaded_video_api_decoy(real_video, previous)
  end

  def save_top_level_api_and_video_constants
    {
      api_defined: Object.const_defined?(:RecordingStudioApi, false),
      api: (Object.const_get(:RecordingStudioApi) if Object.const_defined?(:RecordingStudioApi, false)),
      video_defined: Object.const_defined?(:Video, false),
      video: (Object.const_get(:Video) if Object.const_defined?(:Video, false))
    }
  end

  def install_unloaded_video_api_decoy(real_video, capture)
    fake_api = Module.new do
      define_singleton_method(:recordable_registration_for) { |_| nil }
      define_singleton_method(:register_recordable_type_api) do |type_name, **kwargs|
        capture.replace(
          name: type_name,
          output_keys: kwargs[:output_keys],
          writable_attributes: kwargs[:writable_attributes],
          field_keys: kwargs[:fields].keys,
          openapi_tags: kwargs.dig(:openapi, :tags)
        )
      end
    end

    RecordingStudioVideo.send(:remove_const, :Video)
    replace_top_level_constant(:Video, top_level_video_decoy)
    RecordingStudioVideo.define_singleton_method(:const_missing) do |name|
      raise NameError, "uninitialized constant RecordingStudioVideo::#{name}" unless name == :Video

      const_set(:Video, real_video)
    end
    replace_top_level_constant(:RecordingStudioApi, fake_api)
  end

  def restore_unloaded_video_api_decoy(real_video, previous)
    restore_top_level_constant(:RecordingStudioApi, previous[:api_defined], previous[:api])
    restore_top_level_constant(:Video, previous[:video_defined], previous[:video])
    if RecordingStudioVideo.singleton_class.method_defined?(:const_missing, false)
      RecordingStudioVideo.singleton_class.send(:remove_method, :const_missing)
    end
    RecordingStudioVideo.const_set(:Video, real_video) unless RecordingStudioVideo.const_defined?(:Video, false)
  end

  def replace_top_level_constant(name, value)
    Object.send(:remove_const, name) if Object.const_defined?(name, false)
    Object.const_set(name, value)
  end

  def restore_top_level_constant(name, was_defined, previous)
    Object.send(:remove_const, name) if Object.const_defined?(name, false)
    Object.const_set(name, previous) if was_defined
  end

  def top_level_video_decoy
    Class.new do
      def self.name = "DecoyVideo"

      const_set(:WRITABLE, %i[decoy].freeze)
      const_set(:DERIVED, %i[decoy_derived].freeze)
    end
  end

  def workspace_root
    actor = dummy_write_actor
    root = RecordingStudio.create_root_recording!(
      Workspace.create!(name: unique_name("Video Workspace")),
      actor: actor
    )
    grant_dummy_owner!(root, actor: actor)
    root
  end

  def record_video(root, url, title: "Launch", description: "Teaser")
    root.record(RecordingStudioVideo::Video, parent_recording: root) do |video|
      video.title = title
      video.url = url
      video.description = description
    end
  end

  def record_child(recordable, root_recording, parent_recording)
    RecordingStudio.record!(
      action: "created",
      recordable: recordable,
      root_recording: root_recording,
      parent_recording: parent_recording
    ).recording
  end

  def unique_name(prefix)
    "#{prefix} #{SecureRandom.hex(4)}"
  end

  def with_gem_english_backend
    previous_load_path = I18n.load_path.dup
    previous_backend = I18n.backend
    previous_locale = I18n.locale
    I18n.backend = I18n::Backend::Simple.new
    I18n.locale = :en
    begin
      I18n.t("recording_studio.video.errors.url.enter_supported", raise: true)
    rescue I18n::MissingTranslationData
      # expected before gem en.yml is loaded onto this fresh backend
    end
    I18n.backend.load_translations(File.expand_path("../config/locales/en.yml", __dir__))
    yield
  ensure
    I18n.backend = previous_backend
    I18n.locale = previous_locale
    assert_equal previous_load_path, I18n.load_path
  end

  def with_french_enter_supported(french)
    with_gem_english_backend do
      previous_locales = I18n.available_locales
      I18n.backend.store_translations(
        :fr,
        recording_studio: { video: { errors: { url: { enter_supported: french } } } },
        activerecord: {
          errors: {
            models: {
              "recording_studio_video/video" => {
                attributes: { url: { enter_supported: french } }
              }
            }
          }
        }
      )
      I18n.available_locales = Array(previous_locales) | [:fr]
      yield
    ensure
      I18n.available_locales = previous_locales if previous_locales
    end
  end

  def assert_not_video_details_under_locale(message)
    provider = gallery_image_provider(:gallery_fr)
    video = RecordingStudioVideo::Video.new(url: "https://gallery.test/items/photo1")
    I18n.with_locale(:fr) do
      RecordingStudio::ExternalEmbed.with_providers(provider) { refute video.valid? }
      assert_equal [{ error: :enter_supported }], video.errors.details[:url]
      assert_equal [message], video.errors[:url]
      assert_includes video.errors.full_messages.join(" "), message
    end
  end

  def gallery_image_provider(name)
    RecordingStudio::ExternalEmbed::Provider.define(name) do
      host "gallery.test"
      label "Gallery"
      embed_host "gallery.test"
      embeds_as "https://gallery.test/embed/{id}"
      canonical "https://gallery.test/items/{id}"
      match(content_type: :image, aspect: Rational(1, 1)) do
        path %r{\A/items/(?<id>[A-Za-z0-9_-]{1,64})/?\z}
      end
    end
  end
end

class VideoPlayerHelperTest < Minitest::Test
  YOUTUBE_URL = "https://www.youtube.com/watch?v=jNQXAC9IVRw"

  class View
    include RecordingStudio::ExternalEmbed::Helper
    include RecordingStudioVideo::Helper
  end

  def setup
    @view = View.new
  end

  def test_player_renders_the_external_embed_wrapper_for_a_video_and_stays_empty_for_a_bad_url
    video = RecordingStudioVideo::Video.new(url: YOUTUBE_URL, title: "Studio cut")
    html = @view.recording_studio_video_player(video)

    assert_includes html, "recording-studio-external-embed"
    assert_equal ExternalEmbedHttpStub::YOUTUBE_OEMBED_TITLE, ExternalEmbedHttpStub.iframe_title(html)
    refute_equal video.title, ExternalEmbedHttpStub.iframe_title(html)

    empty = @view.recording_studio_video_player(RecordingStudioVideo::Video.new(url: "https://example.com/watch/123"))
    assert_equal "", empty
    assert_predicate empty, :html_safe?

    recording = RecordingStudio::Recording.new
    recording.define_singleton_method(:recordable) { video }
    recording_html = @view.recording_studio_video_player(recording)
    assert_includes recording_html, "recording-studio-external-embed"
    assert_equal ExternalEmbedHttpStub::YOUTUBE_OEMBED_TITLE, ExternalEmbedHttpStub.iframe_title(recording_html)
    assert_equal "", @view.recording_studio_video_player(Object.new)
  end

  def test_player_helper_has_no_provider_specific_branch
    source = File.read(File.expand_path("../lib/recording_studio_video/helper.rb", __dir__))

    refute_includes source, "youtube"
    refute_includes source, "vimeo"
    refute_includes source, "iframe"
    refute_includes source, "content_type"
  end
end
