# frozen_string_literal: true

require_relative 'lib/blocks_common/version'

Gem::Specification.new do |spec|
  spec.name = 'blocks_common'
  spec.version = BlocksCommon::VERSION
  spec.authors = ['23blocks']
  spec.summary = 'Shared platform code for 23blocks blocks'
  spec.files = Dir['lib/**/*.rb']
  # Wallet still runs ruby 2.6.3; lib code uses no ruby 3 syntax
  # (checked: keyword_init, safe navigation, match? all predate 2.6).
  spec.required_ruby_version = '>= 2.6'
end
