# frozen_string_literal: true

require "active_support/core_ext/hash/indifferent_access"
require "active_support/core_ext/object/blank"
require "active_support/core_ext/object/try"
require "active_support/core_ext/string/inflections" # safe_constantize

# Peer dependencies: see README "Installation"
begin
  require "lib_safe_const"
  require "lib_tool_var"
  require "lib_type_caller"
  require "lib_data_mapping"
  require "lib_action_plan"
rescue LoadError
  raise LoadError,
        "lib_klass_exec_caller requires lib_safe_const, lib_tool_var, lib_type_caller, " \
          "lib_data_mapping, and lib_action_plan. " \
          "See README Installation section for required Gemfile entries."
end

require_relative "lib_klass_exec_caller/version"

# Selector 動態執行器
# 根據設定將 Selector 的請求分派到對應的 Core Class 執行
#
# @note 原 CommonLib::Executor::ExecCaller 模組
module LibKlassExecCaller
  def self.included(base)
    base.include(LibToolVar)
    base.include(LibTypeCaller)
    base.include(LibSafeConst)
    base.include(LibActionPlan)
  end

  # ===-=== Caller Selector Method ===-===
  def exec_caller_selector
    self.sty_selector ||= action_plan_setup(sty_action)
  end

  # ===-=== Caller Setup ===-===
  # TIP: Alias for sty_runtime_setup
  def exec_caller_setup
    # Use Setup Current Data
    self.sty_current ||= {}

    # ===-===-=== Parser Request Params ===-===-===
    build_variable_set(exec_caller_request_param, prefix: "param")
  end

  def exec_caller_request_param
    return {} if @req_params.blank?

    return @req_params if @req_params.is_a?(Hash)

    params_mapping = sty_selector[:request][:permit] || []
    params_ = @req_params.permit(*params_mapping)
    params_.except(:headers)
  end

  # ===-=== Caller Perform ===-===
  # TIP: Alias for sty_runtime_perform
  # Caller Class 實體化並執行
  def exec_caller_perform
    # Use Setup Current Data
    self.sty_current ||= {}

    # ===-===-=== Build Caller Current Setup ===-===-===
    self.sty_current[:caller] ||= action_plan_caller(sty_selector[:exec])

    # 執行 Caller 物件
    # Klass Name to Class Object / 字串物件化 ==> sty_caller
    self.sty_caller ||=
      sty_current[:caller].safe_constantize.tap do
        # VERIFY `Caller` 物件是否存在
        # IMPORTANT!!! 安全機制
        #   - 如果 safe_constantize 不到 klass 就 raise error
        valid_of_value_blank? :action_error, it
      end

    # 執行 caller 物件，並取得回傳結果
    #   sty_caller.execute(*args) or sty_caller.new(*args).perform! ==> sty_data
    self.sty_data ||=
      exec_caller_runtime&.with_indifferent_access.tap do |item|
        # sty_data Not Hash (<Error>) ==> 發生錯誤
        valid_of_value_blank? (item.try(:type) || :exec_caller_error), !item.is_a?(Exception)

        # 自動解碼 @data_* 變數
        #   sty_data(Hash) ==> @data_*
        build_variable_set(item, prefix: :data)
      end
  end

  # 使用 <LibMockFake> #mock_fake_runtime 元件
  #   ==> alias_method :exec_caller_perform_with_fake, :mock_fake_runtime
  #
  # def exec_caller_perform_with_fake; end

  def exec_caller_runtime
    # 材料準備 sty_current 完成
    self.sty_current = action_plan_attrs(sty_current, sty_selector, sty_caller)

    # fake 模式
    return exec_caller_perform_with_fake if exec_caller_fake_mode?

    self.sty_attrs = [*sty_current[:args]&.values, sty_current[:opts].presence].compact
    # 執行 Caller 物件 - execute 方法(通常模式)
    return self.sty_caller.execute(*sty_attrs) if sty_caller.respond_to?(:execute)

    # 執行 Caller 物件 - new.perform! 方法
    # Caller 物件 -> 實體化 new ==> @exec
    @exec = sty_caller.new(*sty_attrs)
    # `Caller` 物件的方法是否存在

    valid_of_value_blank? :caller_not_defined, !sty_caller.method_defined?(@caller_current[:perform])
    # Caller 物件 -> 實體化 new -> 方法 perform! => Result ==> sty_data
    @exec.try(@caller_current[:perform])
  end

  # ===-=== Caller Payload ===-===
  # TIP: Alias for sty_runtime_payload
  def exec_caller_payload
    self.sty_payload ||= data_mapping(self, sty_selector[:payload] || {})
  end

  # ===-=== Caller Helper Method etc... ===-===
  # 是否是 DEVELOPMENT or TEST 環境
  def exec_caller_fake_mode?
    (Rails.env.test? || Rails.env.development?) && (@mock_return_error.present? || @mock_return_data.present?)
  end

  # ===-=== Caller Perform Ex ===-===
  # TODO!!! 單一錢包 投注-結算-取消 需要跟 Swt::* 整合
  def exec_caller_perform_with_swt
    # Use Setup Current Data
    self.sty_current ||= {}

    self.sty_current[:caller] ||= exec_caller_build_caller

    # 一筆，多筆(使用 Job)
    self.sty_caller

    # 執行 caller 物件 單筆直接執行後回傳
    self.sty_data
  end
end
