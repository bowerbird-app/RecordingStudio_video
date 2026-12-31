# Upgrading Recording Studio Video

This gem requires:

- Ruby `>= 3.3.0`
- Rails `~> 8.1.0`
- `recording_studio` `>= 7.0`, `< 8.0`
- `recording_studio_external_embed` `>= 0.6.0`
- `flat_pack` `>= 0.1.341`

Those floors match `recording_studio_video.gemspec`. Development and dummy Gemfiles may pin newer tags; hosts only need the gemspec ranges.

Current development pins are Recording Studio `v7.17.0` (`~> 7.17`), Flatpack `v0.5.42` (`~> 0.5`), Accessible `v0.71.0`, Trashable `v1.3.4`, Cache `v0.11.0`, Root Switchable `v0.22.1`, Metrics `v0.12.0`, and External Embed `v0.10.0`. Dummy development/test also pins API `v1.33.0`, Logs `v0.9.0`, Moveable `v6.1.1`, and Icons `v0.6.0` for the Video API boot test. Hosts do not need those pins unless they load the same gems. Dummy `config/recording_studio_api.yml` sets `root_type: Workspace`. API 1.26 and newer raise at boot without it. API omits list `meta.total_count` unless the request passes `include_total=true`. This gem does not read that field. Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not. The dummy app does not copy them. flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration. The dummy Tailwind `@source` stays on `vendor/engines/flat_pack/app/components`. `tailwindcss:build` relinks that path to the installed Flatpack revision. Do not rerun `flat_pack:install`.

## This release (0.8.0)

Bump the gem to `0.8.0`. No migration from this gem. Development and dummy Gemfiles pin Recording Studio `v7.17.0` and Flatpack `v0.5.42`. Gemspec floors stay `recording_studio >= 7.0`, `< 8.0`, `recording_studio_external_embed >= 0.6.0`, and `flat_pack >= 0.1.341`. Hosts do not need the development pins unless they load the same gems.

## This release (0.7.2)

Bump the gem to `0.7.2`. No migration from this gem. Video API output types follow Recording Studio API 1.31. `url` is a string on `output_keys`. `title` and `description` are nullable strings on `output_keys`. `provider`, `canonical_url`, and `content_type` are nullable strings on the field. Do not pass `openapi:` on a field. Writable attributes stay `title`, `url`, and `description`. The registration still sets no OpenAPI tags. Hosts that load API 1.26 or newer still set `root_type` on each API.

## This release (0.7.1)

Bump the gem to `0.7.1`. No migration from this gem. URL validation uses Active Record error symbols and phrase-form messages so `errors.full_messages` no longer prefixes External Embed's `That URL…` sentences. Form helpers still render `errors[:url]`. Hosts that overrode `recording_studio.video.errors.url.enter_supported` should also override `activerecord.errors.models.recording_studio_video/video.attributes.url.enter_supported`. The dummy test database name is `recording_studio_video_test`.

## This release (0.7.0)

Bump the gem to `0.7.0`. No migration from this gem. Development and dummy Gemfiles pin Recording Studio `v7.8.0` and Flatpack `v0.2.0`. Gemspec floors stay `recording_studio >= 7.0`, `< 8.0` and `flat_pack >= 0.1.341`, so hosts on Flatpack 0.1.x still resolve. Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not. flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration.

- `20261116120000_add_recording_studio_events_timeline_index` (7.4)
- `20261116230000_add_recording_studio_recordings_root_type_creation_index` (7.4)
- `20261117120000_enforce_recording_studio_recording_root_invariant` (7.5)
- `20261117200000_replace_recording_studio_recordings_root_index` (7.7)

## This release (0.6.5)

Bump the gem to `0.6.5`. No migration from this gem. `RecordingStudioVideo::Api.register!` passes `auto_capability_actions: false`. Trash, Restore, Purge, and List trash bin are not added to the Video public API. Writable fields stay `title`, `url`, and `description`. Derived fields stay `provider`, `canonical_url`, and `content_type`. The registration still sets no OpenAPI tags.

## This release (0.6.4)

Bump the gem to `0.6.4`. No migration from this gem. Hosts that install Recording Studio 7.4, 7.5, or 7.7 MUST run the four migrations listed above. Hosts that load API 1.12 or newer need `config/recording_studio_api.yml`. Clients that read API list `meta.total_count` pass `include_total=true`.

## First install

1. Add `recording_studio_video` next to Recording Studio, External Embed, and Flatpack.
2. Run `bin/rails generate recording_studio_video:install`.
3. Run `bin/rails generate recording_studio_video:migrations`, then `bin/rails db:migrate`.
4. Add `"RecordingStudioVideo::Video"` to `config.recordable_types`.
5. Include `RecordingStudio::Capabilities::Videos.to` on the parent model.

The install generator does not mount a route. The host owns the form, the routes, and the buttons.

## This release (0.6.0)

Bump the gem to `0.6.0`. Hosts need Recording Studio 7.0 or newer, below 8.0, and External Embed 0.6.0 or newer. `RecordingStudio.root_recording_for` only finds a root and returns `nil` when there is none. Create a root with `RecordingStudio.create_root_recording!(recordable, actor:)`. Run the Recording Studio migration that adds `recording_studio_events.root_recording_id`. This gem adds no table of its own.

Dummy `authorize_write` still checks Accessible on an existing root. A present actor may create a root. Do not set `allow_unauthorized_writes`. Private Workspace still has no access grant. Playback still goes through External Embed, so a private video has no public or guessable URL of its own.

## 0.5.1

Bump the gem to `0.5.1`. Hosts that still use External Embed 0.1.x keep working; 0.2.x is now allowed. Dummy videos go through Accessible (`authorized?` / `root_recordings_for`) instead of unscoped `Recording.find`. Development pins Recording Studio `v6.5.0`, Accessible `v0.24.2`, Trashable `v0.12.3`, Metrics `v0.7.3`, and External Embed `v0.2.2`. Dummy development/test also pins `recording_studio_api` `v0.17.1` and Logs `v0.7.4` for the Video API boot test. No migration.

## 0.5.0

Hosts need Recording Studio 6.3.0 or newer and Flatpack 0.1.341 or newer. Bump the gem to `0.5.0`. Rebuild host Tailwind and reload kit CSS. No migration. `RecordingStudioVideo.configuration.layout` stays `nil` unless a host sets it.
