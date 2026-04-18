# lib_klass_exec_caller

> Selector 動態執行器 mixin — 把 action 派發至 Caller Class 並執行，搭配 `LibActionPlan` + `LibStrategyFlow`。
> Selector dispatch engine — resolves an action to a Caller Class and executes it; pairs with `LibActionPlan` + `LibStrategyFlow`.

[中文](#中文) | [English](#english)

---

## 中文

`LibKlassExecCaller` 是「Selector/Caller 派發架構」的執行端。它把 `LibActionPlan` 解析出的 Caller class 名稱 → 真的 Class、填充 `args/opts`、呼叫 `execute` 或 `new.perform!`，把結果寫進 `sty_data` 並自動展開為 `@data_*` 實例變數。

### 安裝

本 gem 與**五支** peer dependencies 皆以 GitHub tag 安裝。在 `Gemfile` 加入：

```ruby
gem "lib_safe_const",        github: "ohmkao/lib_safe_const",        tag: "v1.0.0"
gem "lib_tool_var",          github: "ohmkao/lib_tool_var",          tag: "v1.0.0"
gem "lib_type_caller",       github: "ohmkao/lib_type_caller",       tag: "v1.0.0"
gem "lib_data_mapping",      github: "ohmkao/lib_data_mapping",      tag: "v1.0.0"
gem "lib_action_plan",       github: "ohmkao/lib_action_plan",       tag: "v1.0.0"
gem "lib_klass_exec_caller", github: "ohmkao/lib_klass_exec_caller", tag: "v1.0.0"
```

然後：

```bash
bundle install
```

- **需要 Ruby `>= 3.4`**
- **需要 ActiveSupport `>= 6.0`**
- **使用者環境**：Rails（`Rails.env` + `ActionController::Parameters`）

### Host Class 介面要求

host 類別必須：
- `include` 以下模組（`LibKlassExecCaller` 會自動幫你 include `lib_tool_var` / `lib_type_caller` / `lib_safe_const` / `lib_action_plan`）
- **另外手動** `include LibDataMapping`（`exec_caller_payload` 呼叫 `data_mapping`）
- 搭配 `LibStrategyFlow` 提供 `sty_*` 存取器（`sty_selector` / `sty_current` / `sty_caller` / `sty_data` / `sty_attrs` / `sty_action` / `sty_payload`）
- 提供 `valid_of_value_blank?(type, condition)` 方法
- 提供 `PROC_ACTION_PLAN_MAPPING` 常數（由 `LibActionPlan` 使用）

### 典型使用

```ruby
class MySelector
  STY_VARS = %i[selector current caller data attrs action payload].freeze
  STY_FLOWS = {
    selector: :exec_caller_selector,
    setup:    :exec_caller_setup,
    perform:  :exec_caller_perform,
    payload:  :exec_caller_payload,
  }.freeze
  STY_PERFORM = :perform!

  PROC_ACTION_PLAN_MAPPING = proc { |action|
    { login: { exec: { caller_class: "Api::Users::Authenticate" }, ... } }[action]
  }

  include LibSafeConst
  include LibDataMapping
  include LibStrategyFlow
  include LibActionPlan
  include LibKlassExecCaller

  def valid_of_value_blank?(type, cond)
    raise "#{type}" unless cond
  end
end

MySelector.new.tap { |s| s.sty_action = :login }.perform!
# => 透過 selector → setup → perform → payload 的 flow 自動派發到 Api::Users::Authenticate
```

### Fake 模式

`test` / `development` 環境下，若設定 `@mock_return_data` 或 `@mock_return_error`，`exec_caller_runtime` 會跳過真實呼叫，改執行 host 提供的 `exec_caller_perform_with_fake`（典型由 `lib_mock_fake` 提供）。

### 開發

```bash
bundle install
bundle exec rspec
```

### 授權

[MIT License](LICENSE)

### 相關

本 gem 自 [Abyss Portal](https://github.com/ohmkao/abyss_portal) 專案的 `app/lib/` 系列通用模組抽出。**為本系列最後一支 gem**（完整 18 支）。

---

## English

`LibKlassExecCaller` is the execution side of a Selector/Caller dispatch architecture. It turns the caller class name resolved by `LibActionPlan` into a real Class, populates `args/opts`, calls `execute` or `new.perform!`, and writes the result into `sty_data` with auto-expansion to `@data_*` instance variables.

### Installation

This gem and its **five** peer dependencies install via GitHub tag. Add to `Gemfile`:

```ruby
gem "lib_safe_const",        github: "ohmkao/lib_safe_const",        tag: "v1.0.0"
gem "lib_tool_var",          github: "ohmkao/lib_tool_var",          tag: "v1.0.0"
gem "lib_type_caller",       github: "ohmkao/lib_type_caller",       tag: "v1.0.0"
gem "lib_data_mapping",      github: "ohmkao/lib_data_mapping",      tag: "v1.0.0"
gem "lib_action_plan",       github: "ohmkao/lib_action_plan",       tag: "v1.0.0"
gem "lib_klass_exec_caller", github: "ohmkao/lib_klass_exec_caller", tag: "v1.0.0"
```

```bash
bundle install
```

- **Requires Ruby `>= 3.4`**
- **Requires ActiveSupport `>= 6.0`**
- **Consumer environment**: Rails (`Rails.env` + `ActionController::Parameters`)

### Host Class Contract

The host class must:
- `include` the prerequisites (`LibKlassExecCaller` auto-includes `lib_tool_var` / `lib_type_caller` / `lib_safe_const` / `lib_action_plan`)
- **Also manually** `include LibDataMapping` (for `exec_caller_payload`)
- Pair with `LibStrategyFlow` for the `sty_*` accessors (`sty_selector` / `sty_current` / `sty_caller` / `sty_data` / `sty_attrs` / `sty_action` / `sty_payload`)
- Provide `valid_of_value_blank?(type, condition)`
- Provide `PROC_ACTION_PLAN_MAPPING` (used by `LibActionPlan`)

### Typical Usage

```ruby
class MySelector
  STY_VARS = %i[selector current caller data attrs action payload].freeze
  STY_FLOWS = {
    selector: :exec_caller_selector,
    setup:    :exec_caller_setup,
    perform:  :exec_caller_perform,
    payload:  :exec_caller_payload,
  }.freeze
  STY_PERFORM = :perform!

  PROC_ACTION_PLAN_MAPPING = proc { |action|
    { login: { exec: { caller_class: "Api::Users::Authenticate" }, ... } }[action]
  }

  include LibSafeConst
  include LibDataMapping
  include LibStrategyFlow
  include LibActionPlan
  include LibKlassExecCaller

  def valid_of_value_blank?(type, cond)
    raise "#{type}" unless cond
  end
end

MySelector.new.tap { |s| s.sty_action = :login }.perform!
# => dispatches to Api::Users::Authenticate via selector → setup → perform → payload
```

### Fake Mode

In `test` / `development`, when `@mock_return_data` or `@mock_return_error` is set, `exec_caller_runtime` skips the real call and invokes `exec_caller_perform_with_fake` (typically from `lib_mock_fake`).

### Development

```bash
bundle install
bundle exec rspec
```

### License

[MIT License](LICENSE)

### Origin

Extracted from the shared utility modules under `app/lib/` in the [Abyss Portal](https://github.com/ohmkao/abyss_portal) project. **The final gem of the series** (18 in total).
