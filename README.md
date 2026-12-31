# Recording Studio Video

Recording Studio Video stores one external video as a Recording Studio recordable. The row keeps a title, a URL, and a description. Playback and URL checks go through Recording Studio External Embed.

## What this gem does not do

This gem does not upload video files. It does not transcode video. It does not parse provider URLs. It does not call the YouTube Data API.

Provider details stay on the embed returned by `RecordingStudio::ExternalEmbed.resolve`. They are not columns.

## Install

Add the gem next to Recording Studio, External Embed, and Flatpack.

```ruby
gem "recording_studio", ">= 7.0", "< 8.0"
gem "recording_studio_external_embed", ">= 0.6.0"
gem "flat_pack", ">= 0.1.341"
gem "recording_studio_video", "~> 0.8.0"
```

This repository pins Recording Studio `v7.17.0` (`~> 7.17`) and Flatpack `v0.5.42` (`~> 0.5`). Accessible is `v0.71.0`, Trashable `v1.3.4`, Cache `v0.11.0`, Root Switchable `v0.22.1`, Metrics `v0.12.0`, and External Embed `v0.10.0`. Gemfiles do not rewrite `Gem::Specification`. Dummy development/test pins `recording_studio_api` `v1.33.0` (`require: false`), Logs `v0.9.0`, Moveable `v6.1.1`, and Icons `v0.6.0` so the Video API boot test can load the real registry next to External Embed `v0.10.0`. The dummy importmap does not pin `flat_pack/heroicons`. The dummy config `config/recording_studio_api.yml` sets `root_type: Workspace`. API omits list `meta.total_count` unless the request passes `include_total=true`. This gem does not read that field. Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not: `20261116120000_add_recording_studio_events_timeline_index`, `20261116230000_add_recording_studio_recordings_root_type_creation_index`, `20261117120000_enforce_recording_studio_recording_root_invariant`, and `20261117200000_replace_recording_studio_recordings_root_index`. The dummy app does not copy those migrations. This gem does not depend on the YouTube Data API gem. When a host already loads `RecordingStudioApi`, a video registers `title`, `url`, and `description` as writable fields. `url` is a string. `title` and `description` are nullable strings. Those types sit on `output_keys`. `provider`, `canonical_url`, and `content_type` are read-only nullable strings derived at response time, declared on the field. The registration does not set OpenAPI tags. It passes `auto_capability_actions: false`, so capability actions are not auto-registered. Trash, Restore, Purge, and List trash bin stay off the Video public API when a host turns on trashable. Registration resolves `::RecordingStudioVideo::Video` from `to_prepare` (not the engine `after_initialize` initializer); a top-level `Video` constant and an early model `require` are not required.

Create a workspace root with `RecordingStudio.create_root_recording!(workspace, actor:)`. `root_recording_for` only finds a root.

Page headings on the shared layout come from `content_for :title` and `content_for :subtitle`. `RecordingStudioVideo.configuration.layout` is `nil` unless a host sets it. `nil` uses the host Recording Studio layout, then `recording_studio/default_layout`.

Then install the config and the table.

```bash
bin/rails generate recording_studio_video:install
bin/rails generate recording_studio_video:migrations
bin/rails db:migrate
```

Add the type and keep declaration checks on.

```ruby
RecordingStudio.configure do |config|
  config.recordable_types = ["Workspace", "RecordingStudioVideo::Video"]
  config.require_recordable_declarations = true
end
```

The install generator does not mount a route. The host owns the form, the routes, and the buttons.

## External Embed

Validation and the player both resolve the stored URL with `RecordingStudio::ExternalEmbed.resolve`. A stored URL is valid when that resolution returns an embed whose content type is video. That resolution is the only provider check in this gem.

The shipped External Embed catalog is YouTube and Vimeo. When External Embed adds another video provider, this gem keeps the same `url` column. No migration is required.

## Fields

`RecordingStudioVideo::Video::WRITABLE` is `title`, `url`, and `description`.

Blank title and description are stored as nil. The URL is stripped and kept as entered. The gem does not copy the embed title, description, canonical URL, or embed URL onto the row.

`provider`, `canonical_url`, and `content_type` are derived readers. They return strings or nil. They are not columns.

The form param key is `video`. The Recording Studio type string stays `RecordingStudioVideo::Video`. Error lookups use `model_name.i18n_key` `recording_studio_video/video`.

## Create a video

`record` defaults the parent to the root. Pass `parent_recording:` when the video should sit under that root.

```ruby
root.record(RecordingStudioVideo::Video, parent_recording: root) do |video|
  video.title = "Me at the zoo"
  video.url = "https://www.youtube.com/watch?v=jNQXAC9IVRw"
  video.description = "The first video uploaded to YouTube."
end
```

A saved video is immutable. Change it with `revise`.

```ruby
root.revise(recording) do |video|
  video.description = "Updated description."
end
```

`root.videos` returns child recordings of type `RecordingStudioVideo::Video`, ordered by `created_at`.

## Mount videos on a parent

Include the capability on the parent model. Workspace is the usual parent. There is no parent-type list to configure.

```ruby
class Workspace < ApplicationRecord
  recording_studio_recordable label: "Workspace", root: true
  include RecordingStudio::Capabilities::Videos.to
end
```

`Videos.to` takes no arguments. A type that does not include it cannot record a video.

## Helpers

The engine includes two helpers into Action Controller, the same way External Embed includes `recording_studio_external_embed`.

`recording_studio_video_fields(video)` renders Title, Video URL, and Description with Flatpack, with space between each field. The URL hint is `Paste a link to a supported video, such as YouTube.` URL errors use `video.errors[:url]` (joined at render). Field labels, the URL hint, and this gem's not-video Copy key resolve through `recording_studio.video.*` (`Copy`); English comes from `config/locales/en.yml` only (no English `default:`). Hosts override those keys in their own `config/locales`. URL validation uses Active Record symbols (`unsupported`, `malformed`, `invalid`, `enter_supported`) under `activerecord.errors.models.recording_studio_video/video.attributes.url`. Phrase-form messages so `errors.full_messages` reads naturally; `recording_studio_video_fields` still renders `video.errors[:url]`. This helper does not render the player.

`recording_studio_video_player(subject)` accepts a `RecordingStudioVideo::Video` or a `RecordingStudio::Recording` whose recordable is a video. It renders that URL with `recording_studio_external_embed`. It does not build an iframe and it does not print the title. Anything else returns an empty HTML-safe string.

Put the player under the fields when `video.content_type` is `"video"`.

## Validation

`url` is required.

| Case | `errors[:url]` | `errors.full_messages` |
| --- | --- | --- |
| Blank | `can't be blank` | `Url can't be blank` |
| Unsupported host | `is not from a supported provider` | `Url is not from a supported provider` |
| Malformed id | `is missing a valid id` | `Url is missing a valid id` |
| URL that cannot be embedded | `can't be embedded` | `Url can't be embedded` |
| Resolved embed that is not a video | `must be a supported video URL` | `Url must be a supported video URL` |

Unresolved provider reasons come from External Embed (`result.reason`). This gem maps those symbols onto Active Record messages. This gem does not keep a provider regex. Hosts that override the not-video Copy key should also override `activerecord.errors.models.recording_studio_video/video.attributes.url.enter_supported`.
