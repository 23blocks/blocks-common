# frozen_string_literal: true

require 'json'
require_relative 'blocks_common/version'
require_relative 'blocks_common/pagination'
require_relative 'blocks_common/payload_normalizer'
require_relative 'blocks_common/param_filter'
require_relative 'blocks_common/errors'
require_relative 'blocks_common/events'
require_relative 'blocks_common/notify'
require_relative 'blocks_common/app_version'
require_relative 'blocks_common/rate_limit'
require_relative 'blocks_common/secrets'

# Shared platform code for 23blocks blocks. Replaces copied files
# that drifted across API repos: pagination, payload normalization,
# log param filtering, error shape, encryption.
# Config stays in each block. Code lives here, one version.
module BlocksCommon
end
