require "simplecov"

SimpleCov.start "rails" do
  enable_coverage :branch
  cover "app/**/*.rb"
end
