require_relative '../lib/rss_feed'

RSpec.describe RssFeed do
  describe "#to_xml" do
    context "when the feed has one post" do
      let!(:post) do
        {
          filename: 'my-post',
          frontmatter: { 'page_title' => 'My Post', 'date' => '2026-05-01' },
          content: '<h1>My Post</h1><p>This is the body of my post.</p>'
        }
      end

      let!(:rss_feed_xml) { RssFeed.new([post], site_url: 'https://www.saturnci.com').to_xml }

      it "includes the post's title" do
        expect(item_text(rss_feed_xml, 'title')).to eq('My Post')
      end

      it "links the item to the post's URL on the site" do
        expect(item_text(rss_feed_xml, 'link')).to eq('https://www.saturnci.com/my-post.html')
      end

      it "uses the post excerpt as the item description" do
        expect(item_text(rss_feed_xml, 'description')).to eq('This is the body of my post.')
      end

      it "formats the publication date in RFC-822" do
        expect(item_text(rss_feed_xml, 'pubDate')).to eq('Fri, 01 May 2026 00:00:00 -0000')
      end

      it "titles the channel" do
        expect(channel_text(rss_feed_xml, 'title')).to eq('SaturnCI Blog')
      end

      it "links the channel to the blog page" do
        expect(channel_text(rss_feed_xml, 'link')).to eq('https://www.saturnci.com/blog.html')
      end
    end

    context "when the feed has an older and a newer post" do
      let!(:older_post) { { filename: 'older', frontmatter: { 'page_title' => 'Older', 'date' => '2026-01-01' }, content: '' } }
      let!(:newer_post) { { filename: 'newer', frontmatter: { 'page_title' => 'Newer', 'date' => '2026-12-01' }, content: '' } }
      let!(:rss_feed_xml) { RssFeed.new([older_post, newer_post], site_url: 'https://www.saturnci.com').to_xml }

      it "lists the newer post first" do
        expect(Nokogiri::XML(rss_feed_xml).css('item title').map(&:text)).to eq(['Newer', 'Older'])
      end
    end
  end

  def item_text(rss_feed_xml, element_name)
    Nokogiri::XML(rss_feed_xml).at_css("item #{element_name}").text
  end

  def channel_text(rss_feed_xml, element_name)
    Nokogiri::XML(rss_feed_xml).at_css("channel > #{element_name}").text
  end
end
