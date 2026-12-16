# frozen_string_literal: true

require 'openssl'
require 'json'

module BlocksCommon
  # Event message signing, extracted from publisher.rb copies
  # (14 blocks, 13 variants). HMAC-SHA256 over message, appid and
  # timestamp. The secret never travels. Receivers verify the
  # signature and the timestamp window, which stops replay.
  module Events
    MAX_SKEW_SEC = 300

    module_function

    def signature(message, appid, secret, timestamp)
      payload = "#{JSON.generate(message)}#{appid}#{timestamp}"
      OpenSSL::HMAC.hexdigest('SHA256', secret, payload)
    end

    def headers(message, appid:, secret:, timestamp: Time.now.to_i)
      {
        appid: appid,
        signature: signature(message, appid, secret, timestamp),
        timestamp: timestamp
      }
    end

    def exchange_name(block, exchange)
      "23blocks.#{block}.#{exchange}.fx"
    end

    def verify(message, appid:, secret:, signature:, timestamp:, now: Time.now.to_i)
      return false if (now - timestamp.to_i).abs > MAX_SKEW_SEC

      expected = signature(message, appid, secret, timestamp)
      secure_compare(expected, signature.to_s)
    end

    def secure_compare(a, b)
      return false unless a.bytesize == b.bytesize

      OpenSSL.fixed_length_secure_compare(a, b)
    end
  end
end
