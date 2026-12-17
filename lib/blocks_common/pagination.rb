# frozen_string_literal: true

module BlocksCommon
  # Pagination parameters, ported from the identical Paginatable
  # concern in 16 blocks. Pure function over a params hash.
  # Simple: ?page=1&records=100. JSON:API: ?page[number]=1&page[size]=100
  module Pagination
    DEFAULT_PAGE = 1
    DEFAULT_RECORDS = 15
    MAX_RECORDS = 100
    MAX_PAGE = 10_000

    module_function

    def params(params, default_page: DEFAULT_PAGE, default_records: DEFAULT_RECORDS)
      [page_number(params, default_page), records_per_page(params, default_records)]
    end

    def page_number(params, default_page)
      raw = extract(params[:page] || params['page'], :number)
      page = safe_integer(raw)
      return default_page unless page.positive?

      [page, MAX_PAGE].min
    end

    def records_per_page(params, default_records)
      page_param = params[:page] || params['page']
      raw = if hash_like?(page_param)
              page_param[:size] || page_param['size']
            elsif page_param.is_a?(Array)
              nil
            else
              params[:records] || params['records'] || params[:per_page] || params['per_page']
            end
      records = safe_integer(raw)
      return default_records unless records.positive?

      [records, MAX_RECORDS].min
    end

    # ActionController::Parameters is not a Hash; duck-type it.
    def hash_like?(value)
      value.respond_to?(:key?)
    end

    def extract(page_param, key)
      if hash_like?(page_param)
        page_param[key] || page_param[key.to_s]
      elsif page_param.is_a?(Array)
        page_param.first
      else
        page_param
      end
    end

    # Only clean numeric strings. Rejects "5abc", "5; DROP TABLE".
    def safe_integer(value)
      return 0 if value.nil?
      return value if value.is_a?(Integer)

      str = value.to_s.strip
      return 0 unless str.match?(/\A\d+\z/)

      str.to_i
    end
  end
end
