describe Taro::Types::ObjectType do
  before do
    stub_const('ExampleObjectType', Class.new(Taro::Types::ObjectType) do
      field :foo, type: 'String', null: false
      field :bar, type: 'String', null: true
    end)
  end

  it 'coerces input' do
    expect(ExampleObjectType.new({ foo: 'FOO' }).coerce_input).to eq(foo: 'FOO', bar: nil)
  end

  it 'coerces response data' do
    expect(ExampleObjectType.new({ foo: 'FOO' }).coerce_response).to eq(foo: 'FOO', bar: nil)
  end

  it 'can coerce input data differently than response data (e.g. more strictly)' do
    expect { ExampleObjectType.new({ foo: :FOO }).coerce_input }
      .to raise_error(Taro::InputError, /must be a String/)
    expect(ExampleObjectType.new({ foo: :FOO }).coerce_response).to eq(foo: 'FOO', bar: nil)
  end

  it 'coerces objects as response data' do
    obj = Struct.new(:foo, :bar).new('FOO', nil)
    expect(ExampleObjectType.new(obj).coerce_response).to eq(foo: 'FOO', bar: nil)
  end

  it 'works recursively' do
    nested = Class.new(described_class) do
      field :qux, type: 'ExampleObjectType', null: false
    end

    expect(nested.new({ qux: { foo: 'FOO' } }).coerce_response).to eq(qux: { foo: 'FOO', bar: nil })
  end

  describe 'nullable field with default' do
    before do
      stub_const('UpdateType', Class.new(Taro::Types::ObjectType) do
        field :foo, type: 'String', null: true, default: 'Hello!'
      end)
    end

    it 'allows the null when explicitly passed' do
      expect(UpdateType.new({foo: nil}).coerce_input).to eq(foo: nil)
    end

    it 'adds the default when omitted' do
      expect(UpdateType.new({}).coerce_input).to eq(foo: 'Hello!')
    end
  end
end
