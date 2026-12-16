# frozen_string_literal: true

require 'securerandom'

module BlocksCommon
  # Secret and identifier generation, one length decision in one place.
  #
  # Secrets are 256-bit. Grover search halves effective strength,
  # so 256-bit stays 128-bit effective. The old default,
  # SecureRandom.urlsafe_base64 with 16 bytes, is 128-bit and
  # falls to 64-bit effective. Too weak for tenant secrets that
  # derive encryption keys.
  #
  # Identifiers stay UUID. They name things, they are not secrets.
  # 122 random bits resist guessing, quantum or classical.
  module Secrets
    SECRET_BYTES = 32

    module_function

    def secret
      SecureRandom.urlsafe_base64(SECRET_BYTES)
    end

    def token
      SecureRandom.hex(SECRET_BYTES)
    end

    def identifier
      SecureRandom.uuid
    end

    # Human-entered code, e.g. device approval. Short by design,
    # so callers must rate-limit and expire it. Not a secret store.
    def short_code(length = 8)
      SecureRandom.alphanumeric(length).upcase
    end
  end
end
