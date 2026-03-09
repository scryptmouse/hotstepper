# frozen_string_literal: true

RSpec.describe Hotstepper::Models::MaterializedView do
  subject { FakeMaterializedView }

  let(:database_adapter) { instance_double(Scenic::Adapters::Postgres) }

  before do
    allow(Scenic).to receive(:database).and_return(database_adapter)
  end

  describe "#readonly?" do
    it "is true" do
      expect(subject.allocate).to be_readonly
    end
  end

  describe ".populated?" do
    before do
      allow(database_adapter).to receive(:populated?).with(subject.table_name).and_return(true)
    end

    it "returns true if the materialized view is populated" do
      expect(subject).to be_populated

      expect(database_adapter).to have_received(:populated?).with(subject.table_name)
    end
  end

  describe ".refresh!" do
    before do
      allow(database_adapter).to receive(:refresh_materialized_view).with(any_args).and_return(nil)
    end

    it "refreshes the materialized view" do
      subject.refresh!

      expect(database_adapter).to have_received(:refresh_materialized_view).with(subject.table_name, concurrently: subject.refreshes_concurrently, cascade: false)
    end

    context "with concurrently: true" do
      it "refreshes the materialized view concurrently" do
        subject.refresh!(concurrently: true)

        expect(database_adapter).to have_received(:refresh_materialized_view).with(subject.table_name, concurrently: true, cascade: false)
      end
    end
  end
end
