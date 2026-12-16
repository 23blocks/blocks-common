# frozen_string_literal: true

module BlocksCommon
  # JSON payload normalization, ported from JsonPayloadNormalizer
  # (16 blocks, 2 variants). Accepts a JSON string, a hash, an
  # array, or any JSON value. Blank becomes nil.
  module PayloadNormalizer
    module_function

    def normalize(value)
      return nil if value.nil?
      return nil if value.is_a?(String) && value.strip.empty?
      return JSON.parse(value) if value.is_a?(String)
      return value.to_h if value.respond_to?(:to_h) && !value.is_a?(Array)

      value
    end

    def extract(params, parent_key, field = :payload)
      raw = params[parent_key] || params[parent_key.to_s]
      return nil unless raw.is_a?(Hash)

      value = raw[field] || raw[field.to_s]
      return nil if value.nil? || (value.is_a?(String) && value.strip.empty?)

      normalize(value)
    end

    def present?(params, parent_key, field = :payload)
      !extract(params, parent_key, field).nil?
    end
  end
end
