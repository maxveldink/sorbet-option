# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = "sorbet-option"
  spec.version = "0.1.0"
  spec.authors = ["Max VelDink"]
  spec.email = ["maxveldink@gmail.com"]

  spec.summary = "Adds Typed::Option to sorbet-runtime, which is a basic, strongly-typed Option monad"
  spec.homepage = "https://github.com/maxveldink/sorbet-option"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 4.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "https://github.com/maxveldink/sorbet-option/blob/main/CHANGELOG.md"

  spec.files = Dir.glob("lib/**/*.rb", base: __dir__) + %w[README.md CHANGELOG.md LICENSE.txt]
  spec.require_paths = ["lib"]

  spec.add_runtime_dependency "sorbet-runtime", "~> 0.6"
end
