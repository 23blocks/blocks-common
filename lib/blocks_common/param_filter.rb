# frozen_string_literal: true

module BlocksCommon
  # One list of params that must never reach logs. Replaces
  # filter_parameter_logging.rb copies (17 blocks, 10 variants).
  # A block may add names. A block may not remove names.
  module ParamFilter
    FILTERED = %i[
      password password_confirmation current_password
      token access_token refresh_token id_token
      api_key api_secret_key api_access_key secret
      authorization cookie session otp mfa_code
      credit_card card_number cvv ssn
      device_code code_verifier client_secret
      private_key encryption_key
    ].freeze

    module_function

    def list(extra = [])
      (FILTERED + Array(extra).map(&:to_sym)).uniq
    end

    # Deep-mask a params hash for logging.
    def mask(params, extra = [])
      names = list(extra).map(&:to_s)
      walk(params, names)
    end

    def walk(value, names)
      case value
      when Hash
        value.each_with_object({}) do |(k, v), out|
          out[k] = names.include?(k.to_s.downcase) ? '[FILTERED]' : walk(v, names)
        end
      when Array
        value.map { |v| walk(v, names) }
      else
        value
      end
    end
  end
end
