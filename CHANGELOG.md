# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-04-19

### Added
- `include LibKlassExecCaller` 為 Selector class 注入完整派發管線（自動 include lib_tool_var / lib_type_caller / lib_safe_const / lib_action_plan）
- `exec_caller_selector` — 從 action 解析 `sty_selector`（透過 `action_plan_setup`）
- `exec_caller_setup` — 初始化 `sty_current` + 將 `@req_params` 展開為 `@param_*` 變數；`ActionController::Parameters` 透過 `permit` + `except(:headers)` 過濾
- `exec_caller_perform` — 建 Caller Class、safe_constantize、執行並寫入 `sty_data`，結果自動展開為 `@data_*` 變數
- `exec_caller_runtime` — 執行入口：支援 `execute` class method 或 `new.perform!` 兩種模式；fake 模式可跳過實際執行
- `exec_caller_payload` — 透過 `data_mapping` 組出最終 payload
- `exec_caller_fake_mode?` — test/development 環境 + `@mock_return_*` 皆存在時啟用
- RSpec 測試覆蓋（11 examples，含 `ActionController::Parameters` 整合測試）

### Dependencies
- **Runtime**：`activesupport >= 6.0`（`Hash#with_indifferent_access` / `Object#try` / `Object#present?` / `Object#blank?` / `String#safe_constantize`）
- **Ruby**：`>= 3.4`（peer `lib_action_plan` 使用 `it` block 參數）
- **使用者環境**：需要 Rails（`Rails.env` + `ActionController::Parameters`）
- **Peer dependencies**（需使用者在 Gemfile 直接 github 安裝）：
  - [`lib_safe_const`](https://github.com/ohmkao/lib_safe_const)
  - [`lib_tool_var`](https://github.com/ohmkao/lib_tool_var)
  - [`lib_type_caller`](https://github.com/ohmkao/lib_type_caller)
  - [`lib_data_mapping`](https://github.com/ohmkao/lib_data_mapping)
  - [`lib_action_plan`](https://github.com/ohmkao/lib_action_plan)

### Notes
- 本 gem 自 Abyss Portal 專案 `app/lib/lib_klass_exec_caller.rb` 抽出（11 examples spec）
- 原實作零程式碼調整（已包含 `except!` → `except` 的 Rails 8 相容性修復）
- Selector class 需搭配 `LibStrategyFlow` 提供 `sty_*` 存取器；需自行提供 `valid_of_value_blank?` 方法
- **為「Lib\* gem 化工程」最後一支**
