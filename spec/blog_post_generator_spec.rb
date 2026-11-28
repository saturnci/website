require_relative "../lib/blog_post_generator"

RSpec.describe BlogPostGenerator do
  describe "#slug" do
    context "when a valid title is supplied" do
      it "returns a slugified version of the title" do
        expect(BlogPostGenerator.new(title: "My Great Post").slug).to eq("my-great-post")
      end
    end

    context "when the title contains an apostrophe" do
      it "strips the apostrophe" do
        expect(BlogPostGenerator.new(title: "Improving on Sandi Metz's Gear Class").slug).to eq("improving-on-sandi-metzs-gear-class")
      end
    end

    context "when a blank title is supplied" do
      it "raises an error" do
        expect { BlogPostGenerator.new(title: "").slug }.to raise_error("Title cannot be blank")
      end
    end
  end

  describe "#frontmatter" do
    let!(:frontmatter) { BlogPostGenerator.new(title: "My Great Post", date: Date.new(2026, 11, 3)).frontmatter }

    it "sets the page title to the title" do
      expect(frontmatter).to include("page_title: My Great Post\n")
    end

    it "sets the nav to the slug" do
      expect(frontmatter).to include("nav: my-great-post\n")
    end

    it "sets the date" do
      expect(frontmatter).to include(%(date: "2026-11-03"\n))
    end

    it "marks the post as a draft" do
      expect(frontmatter).to include("draft: true\n")
    end
  end

  describe "#boilerplate" do
    it "includes the title in an h1 and the page content wrapper" do
      expected = <<~HTML

        <div class="container page-container">
          <h1>My Great Post</h1>

          <div class="page-content">
          </div>
        </div>
      HTML

      expect(BlogPostGenerator.new(title: "My Great Post").boilerplate).to eq(expected)
    end
  end
end
