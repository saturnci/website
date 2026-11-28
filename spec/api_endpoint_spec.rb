require_relative '../lib/api_endpoint'
require 'yaml'

RSpec.describe APIEndpoint do
  describe "#to_html" do
    context "when given a GET endpoint" do
      let!(:endpoint_yaml) do
        <<~YAML
          endpoint_key: "GET /test_suite_runs"
          description: "List test suite runs"
          base_url: "https://app.saturnci.com/api/v1"
          auth: "Bearer Auth (PERSONAL_ACCESS_TOKEN)"
          response:
            - id: "550e8400-e29b-41d4-a716-446655440000"
        YAML
      end

      let!(:endpoint_html) { APIEndpoint.new(endpoint_yaml).to_html }

      it "shows the description as a heading" do
        expect(endpoint_html).to include("<h2>List test suite runs</h2>")
      end

      it "shows the endpoint key" do
        expect(endpoint_html).to include("<code>GET /test_suite_runs</code>")
      end

      it "shows a curl command for the endpoint" do
        expect(endpoint_html).to include('curl -H "Authorization: Bearer PERSONAL_ACCESS_TOKEN" https://app.saturnci.com/api/v1/test_suite_runs')
      end

      it "does not leak the YAML document marker" do
        expect(endpoint_html).not_to include("<code>---\n")
      end

      it "shows the sample response as pretty-printed JSON" do
        expect(endpoint_html).to include(%(<code class="language-json">[\n  {\n    "id": "550e8400-e29b-41d4-a716-446655440000"\n  }\n]</code>))
      end
    end
  end
end
