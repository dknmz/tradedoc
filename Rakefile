# frozen_string_literal: true

require "bundler/gem_tasks"
require "rspec/core/rake_task"

# Tests for ActiveRecord extensions require loading the ActiveRecord gem which
# also causes ActiveSupport to be loaded and monkey-patch the global namespace.
# We *do not* want library code to accidentally rely on ActiveSupport.
# To ensure it can't, tests relying on ActiveRecord get run separately.
RSpec::Core::RakeTask.new(:spec) do |t|
  t.exclude_pattern = "spec/active_record/**/*.rb"
end

RSpec::Core::RakeTask.new(:spec_ar) do |t|
  t.pattern = "spec/active_record/**/*_spec.rb"
end

require "standard/rake"

task default: %i[spec spec_ar standard]
