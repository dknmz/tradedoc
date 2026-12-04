module Tradedoc
  module Code
    Error = Class.new(Tradedoc::Error)
    NotFoundError = Class.new(Error)
  end
end

require_relative "code/base"

require_relative "code/agency"
require_relative "code/document_type"
require_relative "code/incoterm"
require_relative "code/national_clearing_system"
require_relative "code/order_type"
require_relative "code/payment_means_type"
require_relative "code/tax_category"
