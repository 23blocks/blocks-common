# frozen_string_literal: true

require 'net/http'
require 'json'

module BlocksCommon
  # Slack webhook notification, extracted from notify_slack.rb
  # copies (14 blocks, 6 variants). Never raises into caller code:
  # a failed notification is logged by the caller, not fatal.
  module Notify
    module_function

    # Returns true when sent, false when skipped or failed.
    # enabled: false in development, so local runs stay quiet.
    def slack(hook:, channel:, username:, text:, enabled: true, http: nil)
      return false unless enabled && hook

      uri = URI(hook)
      request = Net::HTTP::Post.new(uri)
      request['Content-Type'] = 'application/json'
      request.body = JSON.generate(channel: channel, username: username, text: text)
      response = (http || Net::HTTP).start(uri.hostname, uri.port, use_ssl: uri.scheme == 'https') do |h|
        h.open_timeout = 5
        h.read_timeout = 5
        h.request(request)
      end
      response.is_a?(Net::HTTPSuccess)
    rescue StandardError
      false
    end
  end
end
