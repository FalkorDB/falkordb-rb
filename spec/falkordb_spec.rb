require_relative 'helper'

describe FalkorDB do
  include_context 'FalkorDB graph'

  def create_graph()
    q = """CREATE (t:node {name: 'src'})"""

    res = @r.query(q)
    expect(res.resultset).to be_nil

    plan = @r.explain(q)
    expect(plan).to include(a_string_matching(/^\s*Create\b/))

    expect(res.stats[:labels_added]).to eq(1)
    expect(res.stats[:nodes_created]).to eq(1)
    expect(res.stats[:properties_set]).to eq(1)
  end

  # Test functions - each validates one or more EXPLAIN and QUERY calls

  context "bare return" do
    it "should map values properly" do
      q = """UNWIND [1, 1.5, null, 'strval', true, false] AS a RETURN a"""
      res = @r.query(q)
      expect(res.resultset).to eq([[1], [1.5], [nil], ["strval"], [true], [false]])
    end
  end

  context "nodes" do
    it "should delete nodes properly" do
      q = """MATCH (t:node) WHERE t.name = 'src' DELETE t"""
      plan = @r.explain(q)
      expect(plan).to include(a_string_matching(/^\s*Delete\b/))
      res = @r.query(q)
      expect(res.resultset).to be_nil
      expect(res.stats[:nodes_deleted]).to eq(1)
    end
  end

  def create_edges
    q = "CREATE (p:node {name: 'src1', color: 'cyan'})-[:edge { weight: 7.8 }]->(:node {name: 'dest1', color: 'magenta'})," \
      " (:node {name: 'src2'})-[:edge { weight: 12 }]->(q:node_type_2 {name: 'dest2'})"
    plan = @r.explain(q)
    expect(plan).to include(a_string_matching(/^\s*Create\b/))
    res = @r.query(q)
    expect(res.resultset).to be_nil
    expect(res.stats[:nodes_created]).to eq(4)
    expect(res.stats[:properties_set]).to eq(8)
    expect(res.stats[:relationships_created]).to eq(2)
  end

  it 'keeps selected graphs and their property names separate' do
    other = client.select_graph("#{@r.graphname}_other")
    begin
      other.query("CREATE (:Other {title: 'other'})")
      expect(@r.query('MATCH (n) RETURN n').resultset).to eq([[[{'name' => 'src'}]]])
      expect(other.query('MATCH (n) RETURN n').resultset).to eq([[[{'title' => 'other'}]]])
    ensure
      begin
        other.delete
      rescue FalkorDB::DeleteError => e
        # A failed CREATE may not have created the graph.
        raise unless e.message == 'ERR Invalid graph operation on empty key'
      end
    end
  end

  context "edges" do
    before { create_edges }

    it "should traverse edges properly" do
      q = """MATCH (a)-[e:edge]->(b:node) RETURN a.name, b, e"""
      plan = @r.explain(q)
      expect(plan.detect { |row| row.include?("Traverse") }).to_not be_nil
      res = @r.query(q)
      expect(res.columns).to eq(["a.name", "b", "e"])
      expect(res.resultset).to eq([["src1", [{"name"=>"dest1"}, {"color"=>"magenta"}], [{"weight"=>7.8}]]])
    end
  end

  context "update" do
    before { create_edges }

    it "should support adding new properties" do
      q = """MATCH (a {name: 'src1'}) SET a.newval = true"""
      plan = @r.explain(q)
      expect(plan.detect { |row| row.include?("Update") }).to_not be_nil
      res = @r.query(q)
      expect(res.stats[:properties_set]).to eq(1)
    end

    it "should print property strings correctly after updates" do
      @r.query("MATCH (a {name: 'src1'}) SET a.newval = true")
      q = """MATCH (a {name: 'src1'}) RETURN a"""
      res = @r.query(q)
      expect(res.resultset).to eq([[[{"name"=>"src1"}, {"color"=>"cyan"}, {"newval"=>true}]]])
    end
  end
end
