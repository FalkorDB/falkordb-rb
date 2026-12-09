require 'falkordb'
require 'securerandom'

RSpec.shared_context 'FalkorDB graph' do
  let(:client) do
    FalkorDB.new(host: ENV.fetch('FALKORDB_HOST', '127.0.0.1'),
                 port: Integer(ENV.fetch('FALKORDB_PORT', '6379')))
  end

  before do
    @r = client.select_graph("falkordb_rb_test_#{SecureRandom.hex(12)}")
    create_graph
  end

  after do
    begin
      @r.delete if @r
    ensure
      client.close if @r
    end
  end
end
