# frozen_string_literal: true

require "setup"

RSpec.describe "LLM::OpenAI::ResponseAdapter::Responds" do
  let!(:provider) { LLM.openai(key: "test") }
  let(:body) do
    LLM::Object.from(
      model: "test-model",
      usage: nil,
      output: [
        {
          type: "message",
          content: [
            {type: "output_text", text: "hello"}
          ]
        },
        {
          type: "function_call",
          call_id: "call_1",
          name: "system",
          arguments: "{\"command\":\"date"
        }
      ]
    )
  end
  let(:http_response) { Struct.new(:body).new(body) }
  let(:response) { LLM::Response.new(http_response) }
  let(:responds) { LLM::OpenAI::ResponseAdapter.adapt(response, type: :responds) }

  it "tolerates malformed tool arguments" do
    expect(responds.choices[0].extra[:tool_calls]).to eq(
      [{id: "call_1", name: "system", arguments: {}}]
    )
  end

  it "exposes content like a completion response" do
    expect(responds.content).to eq("hello\n")
  end

  it "returns 0 cached tokens without usage" do
    expect(responds.cached_tokens).to eq(0)
  end

  context "when usage reports cached input tokens" do
    let(:body) do
      LLM::Object.from(
        model: "test-model",
        output: [],
        usage: {
          input_tokens: 100, output_tokens: 20, total_tokens: 120,
          input_tokens_details: {cached_tokens: 64},
          output_tokens_details: {reasoning_tokens: 12}
        }
      )
    end

    it "returns the cached and reasoning tokens" do
      expect(responds.usage).to have_attributes(input_tokens: 100, cached_tokens: 64, cache_creation_tokens: 0, reasoning_tokens: 12)
    end
  end
end
