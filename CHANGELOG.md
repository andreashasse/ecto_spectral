# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- Requires the next releases of Spectral and spectra.
- **Breaking**: The literal types `true` and `false` are stored as JSON booleans, not as the strings `"true"` and `"false"`. Documents already stored with the strings raise `EctoSpectral.LoadError`, or load as a string if the type also allows `String.t()`. `boolean()` is not affected. Update stored documents when you upgrade, for example for a type `%{accepted: true}` in the column `consent`:

  ```sql
  UPDATE accounts SET consent = jsonb_set(consent, '{accepted}', 'true')
  WHERE consent->'accepted' = '"true"'
  ```

  Version 0.2.0 loads both forms. To run old and new code at the same time, use [a codec that reads both forms](https://hexdocs.pm/spectral/readme.html#literal-booleans-from-older-versions) until the stored documents are updated.
- **Breaking**: `min_length` and `max_length` count Unicode code points. Before, they counted visible characters, so a stored text with emoji or accented letters can now be too long and raise `EctoSpectral.LoadError`.
- **Breaking**: With `float() | integer()`, a stored `1` loads as `1.0`. Put `integer()` first to keep it an integer.
- `nil` in an `atom()` field is stored as `"nil"`, not as `null`. Documents stored with `null` still load, but a query that compares whole documents does not match them.
- `cast/2` accepts a whole number for `float()` in a document.
- The new setting `config :spectra, :field_case, :camel` also changes the keys of stored documents. Put `spectral field_case: :none` on each stored type to keep its keys.

### Fixed
- A large `float()` such as `1.0e10`, which Postgres returns as an integer, now loads.
- `cast/2` returns an error for an invalid document when every key of a map type is optional. Before, it accepted the document and stored `{}`.

## [0.2.0] - 2026-10-31

### Changed
- Requires Spectral 0.17 and spectra 0.17. With `config :spectra, :nil_fields, :null`, a `nil` field in a `jsonb` column is stored as JSON `null` instead of the string `"null"`. The default setting still leaves `nil` fields out.
- Updated `decimal` to 3.2.0 in the lock file.

### Added
- Postgres regression test: with `config :spectra, :nil_fields, :null`, a nil field is stored as JSON `null` in the `jsonb` column, not the string `"null"`, and loads back as `nil`.

## [0.1.0] - 2026-09-14

### Added
- Requires Spectral 0.14 and spectra 0.14.1, the first spectra release that returns an error rather than crashing when a struct type is encoded with a value that is not a map.
- `EctoSpectral.JSONB`, an `Ecto.ParameterizedType` that stores a Spectral-typed value in a `jsonb` column. Parameterized by `:module` and `:type`, with `:on_load_error` to choose what a load failure does.
- `EctoSpectral.LoadError`, raised when a stored document does not match the declared type. Carries the `Spectral.Error` list that `c:Ecto.ParameterizedType.load/3` cannot return.
