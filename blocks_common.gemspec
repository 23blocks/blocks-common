# frozen_string_literal: true

require_relative 'lib/blocks_common/version'

Gem::Specification.new do |spec|
  spec.name = 'blocks_common'
  spec.version = BlocksCommon::VERSION
  spec.authors = ['23blocks']
  spec.summary = 'Shared platform code for 23blocks blocks'
  spec.files = Dir['lib/**/*.rb']
  spec.required_ruby_version = '>= 3.0'
end
