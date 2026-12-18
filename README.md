# Tradedoc

A Ruby library for reading and writing business trade documents such as invoices,
credit notes, remittance advice, etc.

## Formats

There are multiple formats for business documents in current use around the world
and this library aims to be able to support them natively or easily add support for more.

Currently supported:

* **UN/CEFACT** also known as *CII* (Cross-Industry Invoice)
* **UBL**, Universal Business Language

## Installation

Add it to your Gemfile

```ruby
gem "tradedoc"
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake spec` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

### Style

This project uses [Standard](https://github.com/standardrb/standard) as the code style
and all pull requests must be linted using `standardrb`.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/dknmz/tradedoc.

## Resources

### EN 16931

* List of business terms: https://peppolvalidator.com/en16931-business-terms

### UBL

* XSD and sample XML files: https://docs.oasis-open.org/ubl/os-UBL-2.4/

### UN/CEFACT / CII

* XSD: https://unece.org/trade/uncefact/mainstandards

## Ruby support

This library will only support Ruby versions currently in
[active support status](https://endoflife.date/ruby).

## Rails

If you're using `tradedoc` in a Rails app and want to store documents in the database
and manage them as objects on your models, you can use the ActiveRecord extension.

### Setup

First, include the ActiveRecord extension in your application's boot process.
This will register an ActiveRecord attribute type `:tradedoc` and include the
custom serializer and model class macro `has_tradedoc`.

```ruby
# config/application.rb

require "tradedoc/active_record"
```

### Models

Then in your model, set a string or XML attribute as a Tradedoc document.

```ruby
class Invoice < ApplicationRecord
  has_tradedoc :data
end
```

With this setup, you can assign `data=` with an XML document, XML string, or a Tradedoc model.

If you want to be able to assign from a `Hash`, you must specify the `model_class:` option.

```ruby
class Invoice < ApplicationRecord
  has_tradedoc :data, model_class: Tradedoc::Model::Invoice
end
```

By default, documents are serialized with UBL. This can be changed with the `storage_format:` option.

```ruby
class Invoice < ApplicationRecord
  has_tradedoc :data, storage_format: :cii
end
```

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
