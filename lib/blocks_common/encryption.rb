# frozen_string_literal: true

# Tenant-aware encryption, one implementation for each block.
# Replaces encryption_service.rb copies (17 blocks, 13 variants).
#
# New data: tenant key derived from the company secret, salt names
# the block. Old data: shared legacy keys remain decrypt-only
# fallbacks, SHA256 and historical SHA1 derivations.
#
# Require explicitly: require 'blocks_common/encryption'
# Needs activesupport in the host app.
require 'active_support'
require 'active_support/core_ext'
require 'openssl'

module BlocksCommon
  class Encryption
    def initialize(block:, company: nil)
      @block = block
      @company = company
    end

    def self.encrypt(value, block:, company: nil)
      new(block: block, company: company).encrypt(value)
    end

    def self.decrypt(value, block:, company: nil)
      new(block: block, company: company).decrypt(value)
    end

    def encrypt(value)
      ActiveSupport::MessageEncryptor.new(tenant_key).encrypt_and_sign(value)
    end

    def decrypt(value)
      keys = [tenant_key] + fallback_keys
      keys.each_with_index do |key, i|
        begin
          return ActiveSupport::MessageEncryptor.new(key).decrypt_and_verify(value)
        rescue ActiveSupport::MessageEncryptor::InvalidMessage
          raise if i == keys.size - 1
        end
      end
    end

    private

    def tenant_key
      return fallback_keys.first unless @company&.api_secret_key

      ActiveSupport::KeyGenerator.new(@company.api_secret_key)
        .generate_key("23blocks:#{@block}:encryption:#{@company.id}",
                      ActiveSupport::MessageEncryptor.key_len)
    end

    def fallback_keys
      @fallback_keys ||= [
        derive(ENV.fetch('ENCRYPTION_SERVICE_KEY'), ENV.fetch('ENCRYPTION_SERVICE_SALT')),
        derive(ENV.fetch('ENCRYPTION_SERVICE_KEY'), ENV.fetch('ENCRYPTION_SERVICE_SALT'),
               digest: OpenSSL::Digest::SHA1)
      ]
    end

    def derive(secret, salt, digest: nil)
      generator = if digest
                    ActiveSupport::KeyGenerator.new(secret, hash_digest_class: digest)
                  else
                    ActiveSupport::KeyGenerator.new(secret)
                  end
      generator.generate_key(salt, ActiveSupport::MessageEncryptor.key_len)
    end
  end
end
