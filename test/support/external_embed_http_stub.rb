# frozen_string_literal: true

require "json"

# Stubs Recording Studio External Embed HTTP so tests never call live YouTube
# or Vimeo. A missing stub, a failed oEmbed body, or a different title fails
# the player assertions that read the iframe title attribute.
module ExternalEmbedHttpStub
  YOUTUBE_OEMBED_TITLE = "Clip title"
  VIMEO_OEMBED_TITLE = "Vimeo title"

  JPEG = [
    0xFF, 0xD8, 0xFF, 0xC0, 0x00, 0x0B, 0x08,
    0x02, 0xD0, 0x05, 0x00,
    0x01, 0x01, 0x11, 0x00, 0xFF, 0xD9
  ].pack("C*").freeze

  module_function

  def install!
    config = RecordingStudio::ExternalEmbed.configuration
    config.cache = nil
    config.resolver = ->(_host) { ["1.1.1.1"] }
    config.http = method(:respond)
  end

  def respond(uri)
    case uri.host
    when "www.youtube.com", "youtube.com"
      [200, { "title" => YOUTUBE_OEMBED_TITLE, "author_name" => "jawed" }.to_json]
    when "i.ytimg.com"
      [200, JPEG]
    when "vimeo.com", "www.vimeo.com"
      [200, { "title" => VIMEO_OEMBED_TITLE }.to_json]
    else
      raise "unstubbed External Embed HTTP: #{uri}"
    end
  end

  def iframe_title(html)
    html[/<iframe\b[^>]*\btitle="([^"]*)"/, 1]
  end
end
