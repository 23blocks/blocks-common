# frozen_string_literal: true

module BlocksCommon
  # One rate limit policy for each block. Replaces rack_attack.rb
  # copies (17 blocks, 14 variants). Values live here. Each block
  # wires them into Rack::Attack in its initializer:
  #
  #   BlocksCommon::RateLimit::RULES.each do |name, rule|
  #     Rack::Attack.throttle(name, limit: rule[:limit], period: rule[:period]) { |req| req.ip }
  #   end
  module RateLimit
    RULES = {
      'req/ip' => { limit: 600, period: 300 },
      'logins/ip' => { limit: 10, period: 60 },
      'logins/email' => { limit: 5, period: 60 },
      'agent/token' => { limit: 60, period: 60 }
    }.freeze

    SAFELIST_IPS = %w[127.0.0.1 ::1].freeze
  end
end
