# Changelog

All notable changes to Showroom are documented in this file.

## Unreleased

### Fixed

- Related fields are filled with records created in the same run when there are any, so new records are no longer attached to data that existed before.
- References to the object list only offer objects of the type named by the field (Page ID, Table ID...). When the name does not tell the type, the field is skipped.
- Generation no longer walks through large related tables to pick a value.
