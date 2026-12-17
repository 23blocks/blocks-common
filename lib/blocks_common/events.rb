# frozen_string_literal: true

require 'openssl'
require 'json'

module BlocksCommon
  # Event message signing. The signed format is the CRM variant
  # of publisher.rb: HMAC-SHA256 over message, appid and timestamp.
  # Most blocks still sign the message only, with no timestamp.
  # That legacy format has no replay window. Receivers accept it
  # through verify_legacy during migration, then refuse it.
  # The timestamp window bounds replay of the new format to
  # MAX_SKEW_SEC. It does not stop replay inside the window.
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

    def exchange_name(block, exchange, namespace: '23blocks')
      "#{namespace}.#{block}.#{exchange}.fx"
    end

    # Legacy publisher format: HMAC over the message JSON only.
    def legacy_signature(message, secret)
      OpenSSL::HMAC.hexdigest('SHA256', secret, JSON.generate(message))
    end

    def verify_legacy(message, secret:, signature:)
      secure_compare(legacy_signature(message, secret), signature.to_s)
    end

    def verify(message, appid:, secret:, signature:, timestamp:, now: Time.now.to_i)
      return false if (now - timestamp.to_i).abs > MAX_SKEW_SEC

      expected = signature(message, appid, secret, timestamp)
      secure_compare(expected, signature.to_s)
    end

    def secure_compare(a, b)
      return false unless a.bytesize == b.bytesize
      return OpenSSL.fixed_length_secure_compare(a, b) if OpenSSL.respond_to?(:fixed_length_secure_compare)

      # Ruby 2.6 OpenSSL has no fixed_length_secure_compare.
      # Constant-time byte compare, no early exit.
      diff = 0
      a.bytes.each_with_index { |byte, i| diff |= byte ^ b.getbyte(i) }
      diff.zero?
    end
  end
end
