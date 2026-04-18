# frozen_string_literal: true

require "spec_helper"

# =============================================
# 測試用類別
# =============================================
module LibKlassExecCallerSpec
  class CallerService
    include LibSafeConst
    include LibToolVar
    include LibTypeCaller
    include LibDataMapping
    include LibActionPlan
    include LibKlassExecCaller

    # 模擬 sty_* 存取器（來自 LibStrategyFlow）
    attr_accessor :sty, :sty_selector, :sty_current, :sty_action,
                  :sty_caller, :sty_data, :sty_payload, :sty_attrs, :sty_error

    # 模擬 valid_of_value_blank?
    def valid_of_value_blank?(_type, condition)
      raise StandardError, "value blank: #{_type}" unless condition
    end
  end

  # 模擬的 Caller Class（有 execute 方法）
  class MockExecuteCaller
    def self.execute(*args)
      { result: "executed", args: args }
    end
  end

  # 模擬的 Caller Class（使用 new.perform!）
  class MockPerformCaller
    attr_reader :args

    def initialize(*args)
      @args = args
    end

    def perform!
      { result: "performed", args: @args }
    end
  end
end

RSpec.describe LibKlassExecCaller do
  let(:service) { LibKlassExecCallerSpec::CallerService.new }

  # =============================================
  # exec_caller_request_param
  # =============================================
  describe "#exec_caller_request_param" do
    context "@req_params 為 nil" do
      it "回傳空 Hash" do
        service.instance_variable_set(:@req_params, nil)
        expect(service.exec_caller_request_param).to eq({})
      end
    end

    context "@req_params 為 Hash" do
      it "直接回傳 Hash" do
        params = { user_id: 1, action: "login" }
        service.instance_variable_set(:@req_params, params)
        expect(service.exec_caller_request_param).to eq(params)
      end
    end

    context "@req_params 為 ActionController::Parameters" do
      it "透過 permit 過濾參數" do
        raw_params = ActionController::Parameters.new(user_id: 1, action: "login", secret: "xxx")
        service.instance_variable_set(:@req_params, raw_params)
        service.sty_selector = {
          request: { permit: %i[user_id action] },
        }

        result = service.exec_caller_request_param
        result_h = result.to_h
        expect(result_h).to include("user_id" => 1)
        expect(result_h).not_to have_key("secret")
        expect(result_h).not_to have_key("headers")
      end
    end
  end

  # =============================================
  # exec_caller_setup
  # =============================================
  describe "#exec_caller_setup" do
    it "初始化 sty_current 並設定 @param_* 變數" do
      service.instance_variable_set(:@req_params, { user_id: 1, token: "abc" })

      service.exec_caller_setup

      expect(service.sty_current).to eq({})
      expect(service.instance_variable_get(:@param_user_id)).to eq(1)
      expect(service.instance_variable_get(:@param_token)).to eq("abc")
    end
  end

  # =============================================
  # exec_caller_fake_mode?
  # =============================================
  describe "#exec_caller_fake_mode?" do
    context "在 test 環境中" do
      it "有 @mock_return_data 時回傳 true" do
        service.instance_variable_set(:@mock_return_data, { foo: "bar" })
        expect(service.exec_caller_fake_mode?).to be true
      end

      it "有 @mock_return_error 時回傳 true" do
        service.instance_variable_set(:@mock_return_error, "some error")
        expect(service.exec_caller_fake_mode?).to be true
      end

      it "兩者都沒有時回傳 false" do
        expect(service.exec_caller_fake_mode?).to be false
      end
    end
  end

  # =============================================
  # exec_caller_selector
  # =============================================
  describe "#exec_caller_selector" do
    it "呼叫 action_plan_setup 設定 sty_selector" do
      selector_data = { exec: { service: "api", action: "login" }, request: {} }
      allow(service).to receive(:action_plan_setup).with(:login).and_return(selector_data)
      service.sty_action = :login

      result = service.exec_caller_selector

      expect(result).to eq(selector_data)
      expect(service.sty_selector).to eq(selector_data)
    end

    it "已設定 sty_selector 時不重新呼叫" do
      existing = { exec: { service: "cached" } }
      service.sty_selector = existing

      expect(service).not_to receive(:action_plan_setup)
      expect(service.exec_caller_selector).to eq(existing)
    end
  end

  # =============================================
  # exec_caller_payload
  # =============================================
  describe "#exec_caller_payload" do
    it "使用 data_mapping 產生 payload" do
      service.sty_selector = { payload: { name: :first_name } }
      service.instance_variable_set(:@first_name, "Alice")

      # data_mapping 需要 src 是自己 (self)
      # 模擬 instance variable 取值
      allow(service).to receive(:data_mapping).and_return({ name: "Alice" })

      result = service.exec_caller_payload
      expect(result).to eq({ name: "Alice" })
    end

    it "已設定 sty_payload 時不重新計算" do
      service.sty_payload = { cached: true }
      expect(service.exec_caller_payload).to eq({ cached: true })
    end
  end
end
