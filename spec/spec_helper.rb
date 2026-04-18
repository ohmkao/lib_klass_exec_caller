# frozen_string_literal: true

require "active_support"
require "active_support/string_inquirer"
require "action_controller"
require "action_controller/metal/strong_parameters"

# Mock Rails module for testing the gem outside a Rails app
unless defined?(Rails)
  module Rails
    def self.env
      @env ||= ActiveSupport::StringInquirer.new(ENV.fetch("RAILS_ENV", "test"))
    end
  end
end

require "lib_klass_exec_caller"

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.disable_monkey_patching!
  config.warnings = false
  config.order = :random
  Kernel.srand config.seed
end
