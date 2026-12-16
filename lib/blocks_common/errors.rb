# frozen_string_literal: true

module BlocksCommon
  # One error shape for each block. Replaces exception_handler.rb
  # copies (17 blocks, 16 variants). Clients parse one format.
  module Errors
    module_function

    def body(code:, message:, status:)
      {
        error: {
          code: code,
          message: message,
          status: status
        }
      }
    end

    def unauthorized(message = 'Unauthorized')
      body(code: 'unauthorized', message: message, status: 401)
    end

    def forbidden(message = 'Forbidden')
      body(code: 'forbidden', message: message, status: 403)
    end

    def not_found(message = 'Not found')
      body(code: 'not_found', message: message, status: 404)
    end

    def unprocessable(message, details: nil)
      result = body(code: 'unprocessable', message: message, status: 422)
      result[:error][:details] = details if details
      result
    end
  end
end
