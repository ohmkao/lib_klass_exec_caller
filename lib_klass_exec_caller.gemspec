# frozen_string_literal: true

require_relative "lib/lib_klass_exec_caller/version"

Gem::Specification.new do |spec|
  spec.name = "lib_klass_exec_caller"
  spec.version = LibKlassExecCaller::VERSION
  spec.authors = ["Ohm Kao"]
  spec.email = ["ohm.kao@gmail.com"]

  spec.summary = "Selector 動態執行器 mixin — 將 action 分派至 Caller Class 並執行，搭配 LibActionPlan + LibStrategyFlow"
  spec.description = <<~DESC
    LibKlassExecCaller 是 Selector/Caller 派發架構的執行端：以 LibActionPlan
    解析出的 Caller Class 透過 safe_constantize 轉為類別物件、填充 args/opts、
    執行 execute 或 new.perform!，最終結果寫入 sty_data 並自動展開為
    @data_* 實例變數。支援 test/development 環境下的 fake 模式（以
    @mock_return_data / @mock_return_error 跳過實際執行）。
  DESC
  spec.homepage = "https://github.com/ohmkao/lib_klass_exec_caller"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.4"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir[
    "lib/**/*",
    "README.md",
    "LICENSE",
    "CHANGELOG.md"
  ]
  spec.require_paths = ["lib"]

  # Runtime 依賴
  spec.add_dependency "activesupport", ">= 6.0"
  # 使用者環境需要 Rails（Rails.env）— 由使用者專案滿足

  # Peer dependencies：lib_safe_const / lib_tool_var / lib_type_caller /
  # lib_data_mapping / lib_action_plan 需由使用者在 Gemfile 直接加上
  # （github tag 來源的 gem 無法在 gemspec 中聲明依賴，詳見 README）

  spec.add_development_dependency "rspec", "~> 3.13"
  spec.add_development_dependency "actionpack", ">= 6.0" # spec 使用 ActionController::Parameters
end
