require_relative '../lib/site_source'

RSpec.describe SiteSource do
  describe "#filter_pages" do
    let!(:published_page) { { filename: 'published', frontmatter: {} } }
    let!(:draft_page) { { filename: 'draft', frontmatter: { 'draft' => true } } }

    context "in production" do
      let!(:filtered_pages) { SiteSource.new('.', environment: 'production').filter_pages([published_page, draft_page]) }

      it "excludes draft pages" do
        expect(filtered_pages).to contain_exactly(published_page)
      end
    end

    context "in development" do
      let!(:filtered_pages) { SiteSource.new('.', environment: 'development').filter_pages([published_page, draft_page]) }

      it "includes draft pages" do
        expect(filtered_pages).to contain_exactly(published_page, draft_page)
      end
    end
  end
end
