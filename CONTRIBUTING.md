# Contributing to Showroom

Contributions must remain focused on the generic, open-source demo data scenario. Do not include customer-specific data, object dependencies, credentials, environment URLs or local paths.

## Development

- Use Business Central 28 and the Microsoft AL Language extension.
- Work in the `Source` folder defined by `al.code-workspace`.
- Preserve the app ID, publisher, versioning policy, object ranges and published IDs unless a breaking change is explicitly approved.
- Keep new AL fields and captions localized and assign an appropriate `DataClassification`.
- Grant the smallest permission required.

## Pull requests

1. Run the AL compiler with Business Central 28 symbols and do not add new warnings.
2. Keep changes limited to one behavior or release concern.
3. Update `README.md` and `CHANGELOG.md` when public behavior, permissions or installation requirements change.
4. Confirm that the diff contains no secrets, private data or machine-specific paths.
5. Never add a `.app` file to the repository.

## Template format compatibility

The JSON template is a public contract. Add a new version for breaking changes and keep importing idempotent: records that already exist are skipped.
