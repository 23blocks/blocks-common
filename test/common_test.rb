# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../lib/blocks_common'

class CommonTest < Minitest::Test
  def test_pagination_simple
    assert_equal [2, 50], BlocksCommon::Pagination.params({ page: '2', records: '50' })
  end

  def test_pagination_jsonapi
    assert_equal [3, 25], BlocksCommon::Pagination.params({ page: { number: '3', size: '25' } })
  end

  # ActionController::Parameters is not a Hash subclass.
  def test_pagination_jsonapi_parameters_like
    params_like = Class.new do
      def initialize(hash)
        @hash = hash
      end

      def [](key)
        @hash[key] || @hash[key.to_s]
      end

      def key?(key)
        @hash.key?(key) || @hash.key?(key.to_s)
      end
    end
    params = params_like.new(page: params_like.new(number: 5, size: 100))
    assert_equal [5, 100], BlocksCommon::Pagination.params(params)
  end

  def test_pagination_caps_and_defaults
    assert_equal [10_000, 100], BlocksCommon::Pagination.params({ page: '99999', records: '500' })
    assert_equal [1, 15], BlocksCommon::Pagination.params({})
    assert_equal [1, 15], BlocksCommon::Pagination.params({ page: '5abc', records: 'x' })
  end

  def test_payload_normalizer
    assert_equal({ 'a' => 1 }, BlocksCommon::PayloadNormalizer.normalize('{"a":1}'))
    assert_equal [1, 2], BlocksCommon::PayloadNormalizer.normalize([1, 2])
    assert_nil BlocksCommon::PayloadNormalizer.normalize('  ')
    assert_equal({ 'a' => 1 },
                 BlocksCommon::PayloadNormalizer.extract({ profile: { payload: '{"a":1}' } }, :profile))
  end

  def test_param_filter_masks_deep
    masked = BlocksCommon::ParamFilter.mask(
      { user: { password: 'x', name: 'Ana' }, token: 't', items: [{ api_key: 'k' }] }
    )
    assert_equal '[FILTERED]', masked[:user][:password]
    assert_equal 'Ana', masked[:user][:name]
    assert_equal '[FILTERED]', masked[:token]
    assert_equal '[FILTERED]', masked[:items][0][:api_key]
  end

  def test_param_filter_list_cannot_shrink
    assert_includes BlocksCommon::ParamFilter.list, :password
    assert_includes BlocksCommon::ParamFilter.list([:custom]), :custom
  end

  def test_error_shape
    body = BlocksCommon::Errors.unauthorized
    assert_equal 'unauthorized', body[:error][:code]
    assert_equal 401, body[:error][:status]
  end
end

class CommonV2Test < Minitest::Test
  def test_event_signature_round_trip
    msg = { 'id' => 1 }
    h = BlocksCommon::Events.headers(msg, appid: 'app', secret: 's3cret', timestamp: 1000)
    assert BlocksCommon::Events.verify(msg, appid: 'app', secret: 's3cret',
                                       signature: h[:signature], timestamp: 1000, now: 1100)
    refute BlocksCommon::Events.verify(msg, appid: 'app', secret: 'wrong',
                                       signature: h[:signature], timestamp: 1000, now: 1100)
    refute BlocksCommon::Events.verify(msg, appid: 'app', secret: 's3cret',
                                       signature: h[:signature], timestamp: 1000, now: 99_999)
    assert_equal '23blocks.crm.companies.fx', BlocksCommon::Events.exchange_name('crm', 'companies')
  end

  def test_notify_disabled_and_bad_hook
    refute BlocksCommon::Notify.slack(hook: 'https://hooks.example/x', channel: '#a',
                                      username: 'bot', text: 'hi', enabled: false)
    refute BlocksCommon::Notify.slack(hook: 'not a url', channel: '#a',
                                      username: 'bot', text: 'hi')
  end

  def test_app_version
    v = BlocksCommon::AppVersion.parse('1.2.3-beta+42')
    assert_equal '1.2.3-beta+42', v.to_s
    assert BlocksCommon::AppVersion.parse('2.0.0') > v
  end

  def test_rate_limit_rules
    assert_equal 600, BlocksCommon::RateLimit::RULES['req/ip'][:limit]
    assert BlocksCommon::RateLimit::RULES.key?('agent/token')
  end
end

class CommonV021Test < Minitest::Test
  def test_event_legacy_signature_round_trip
    msg = { 'id' => 1 }
    sig = BlocksCommon::Events.legacy_signature(msg, 's3cret')
    assert BlocksCommon::Events.verify_legacy(msg, secret: 's3cret', signature: sig)
    refute BlocksCommon::Events.verify_legacy(msg, secret: 'wrong', signature: sig)
  end

  def test_exchange_name_namespace
    assert_equal 'acme.jarvis.companies.fx',
                 BlocksCommon::Events.exchange_name('jarvis', 'companies', namespace: 'acme')
  end
end

class SecretsTest < Minitest::Test
  def test_secret_is_256_bit
    # urlsafe_base64 of 32 bytes is 43 chars without padding
    assert_equal 43, BlocksCommon::Secrets.secret.length
    assert_equal 64, BlocksCommon::Secrets.token.length
    refute_equal BlocksCommon::Secrets.secret, BlocksCommon::Secrets.secret
  end

  def test_identifier_is_uuid
    assert_match(/\A[0-9a-f-]{36}\z/, BlocksCommon::Secrets.identifier)
  end
end
