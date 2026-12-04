[Unreleased]
------------

### Added

* Support for **Order** documents. This allows generating an outgoing purchase order
  to send to a supplier. At present only **UBL** encoding/decoding is supported.
* Handling invoice business process and specification IDs. Required for Peppol.
* Handling trade party electronic address. Required for Peppol.
* New **ActiveRecord** integration with `has_tradedoc` macro on XML or string fields
  to read/write documents as Tradedoc models.
* `#deep_merge` on models. Duplicates the model and does a deep/recursive updated
  with the given values.
* Model instances now expose `#attributes` as a Hash of element names and values,
  excluding empty values.
* Model instances now have `#as_json` to generate a Hash with no complex Ruby types as values.

### Changed

* `Tradedoc.parse` now raises a `Tradedoc::ParseError` instead of returning `nil`
  when parsing fails.
* Quantity is now its own object that includes the unit code which is required
  to generate a valid document.
* The `base_quantity` attribute on `Price` has been changed from a plain decimal
  to a `Quantity` object.
* Complete list of national clearing systems supported by both CII and UBL
* Trying to assign a non-enumerable value to a collection will raise an `ArgumentError`.
* Calling `#to_h` on models no longer includes keys/attributes that were never
  explicitly assigned to the model.
  returns a copy of the object with the updated values.
* `Code` classes now have uniform behaviour. Each has a `key` and `value` that
  are a `Symbol` and `String` respectively.
* Attributes for currencies are now a `Money::Currency`

### Removed

* `#merge` method on models. Replaced with `#deep_merge`.

### Fixed

* UBL invoices: parsing the `specification_id` (`CustomizationID`)
* UBL: setting the name on the legal entity.
  This is required, but for simplicity, use the same as the party name.

[0.2.0] - 2026-09-30
--------------------

### Added

* `TradeParty` support for `vat_number` and `legal_registration_number`


[0.1.0] - 2026-07-29
--------------------

- Initial release
