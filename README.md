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

## Content validation

Schematron is an ISO standard language to define a list of rules to validate
the content of a file. A basic rule might check the length of a string. A more
advanced rule may check that numeric value of one node is the sum of other nodes.

These rules thus validate the *content* of documents rather than the schema.

Running these validations requires a library that supports XPath 2.0 and XSLT 2.0.
Ruby's Nokogiri relies on `libxml2`, `libxslt`, and `libexslt` and these don't
support XPath 2.0.

The typical way to run Schematron validation is to:
1. Take a `.sch` rules file from a vendor
2. Transpile this to a `.xsl` stylesheet using [SchXslt2]
3. Generate a report by transforming an XML file with the `.xsl` sheet

This library ships with a small Ruby library and Bash script to do these tasks,
but actually running them requires installing `SaxonC-HE` and its binaries
for your platform, so they're not shipped with this gem.

[SaxonC-HE]: https://www.saxonica.com/html/download/c.html
[SchXslt2]: https://codeberg.org/SchXslt/schxslt2

To do Schematron validation in an app, you need the following:
1. SaxonC-HE and schxslt2 available in a directory e.g. `vendor/schematron`.
3. Schematron rules transpiled to XSL stylesheets

Quick first-time setup:
1. Run `bin/schematron setup`
2. Download rules files and place them in `vendor/schematron/rules`
3. Transpile the rules with `bin/schematron transpile`

When complete, your directory structure should look similar to this:

```
vendor/schematron/
├── rules
│   ├── cii
│   │   ├── EN16931-CII.sch
│   │   ├── EN16931-CII.xsl
│   │   ├── PEPPOL-EN16931-CII.sch
│   │   └── PEPPOL-EN16931-CII.xsl
│   ├── Makefile
│   └── ubl
│       ├── EN16931-UBL.sch
│       ├── EN16931-UBL.xsl
│       ├── PEPPOLBIS-T01.sch
│       ├── PEPPOLBIS-T01.xsl
│       ├── PEPPOL-EN16931-UBL.sch
│       └── PEPPOL-EN16931-UBL.xsl
├── SaxonCHE-linux-x86_64-13-1-1
│   ├── README.md
│   ├── SaxonCCoreHE
│   │   └── lib
│   │       ├── libsaxonc-core-he.so -> libsaxonc-core-he.so.13
│   │       ├── libsaxonc-core-he.so.13 -> libsaxonc-core-he.so.13.1.1
│   │       └── libsaxonc-core-he.so.13.1.1
│   └── SaxonCHE
│       ├── bin
│       │   ├── Query
│       │   └── Transform
│       └── lib
│           ├── libsaxonc-he.so -> libsaxonc-he.so.13
│           ├── libsaxonc-he.so.13 -> libsaxonc-he.so.13.1.1
│           └── libsaxonc-he.so.13.1.1
└── schxslt2-1.11.4.xsl
```

### Schematron rule sources:

* PEPPOL: https://docs.peppol.eu/poacc/upgrade-3/
* EN-16931: https://github.com/ConnectingEurope/eInvoicing-EN16931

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
