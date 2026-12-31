# frozen_string_literal: true

source "https://rubygems.org"

gemspec

gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"
gem "recording_studio", "~> 7.17", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"
gem "recording_studio_accessible", "~> 0.71", github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"
gem "recording_studio_cache", "~> 0.11", github: "bowerbird-app/RecordingStudio_cache", tag: "v0.11.0"
gem "recording_studio_external_embed", "~> 0.10", github: "bowerbird-app/RecordingStudio_external_embed", tag: "v0.10.0"
gem "recording_studio_metrics", "~> 0.12", github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"
gem "recording_studio_root_switchable", "~> 0.22",
    github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.22.1"
gem "recording_studio_trashable", "~> 1.3",
    github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.3.4", require: false

gem "devise"
gem "pg", "~> 1.1"
gem "puma"
gem "sprockets-rails"

group :development, :test do
  gem "debug"
  gem "minitest-mock"
  gem "simplecov", require: false
end

group :development do
  gem "rubocop", require: false
  gem "rubocop-rails", require: false
end
