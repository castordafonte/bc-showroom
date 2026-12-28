# Showroom – Demo Data Generator for BC

Showroom is an open-source application for Business Central that **fills the tables of any extension with demo data, without writing code**. Choose an installed extension, review its tables, say how many records you want in each one and either generate the data right away in Business Central or let your AI coding assistant write data that fits the use case of the extension. Showroom is completely free and open-source, distributed under the MIT license. Anyone can contribute or share ideas for its development on GitHub.

> **AI import is the core of Showroom.** Export a template and the instructions, let your AI coding assistant write realistic demo data for your extension from your source code, and import the result back into Business Central.

**[Website and download](https://castordafonte.github.io/en/showroom.html)** · **[User manual](docs/manual.md)**

---

Are you a developer who needs a handful of records in a sandbox to try the pages you just built? A consultant preparing a demo of a custom extension, where every list is empty? Do you write the same "create test data" codeunit for every project and throw it away afterwards?

Standard Business Central only brings demo data for the standard application. For your own extensions you are left with typing records by hand, writing throwaway AL code or maintaining configuration packages that break every time a field changes.

Showroom is a **data generator that does not know your extension, and does not need to**. It reads the tables of the extension from the metadata of Business Central: field names, types, lengths, primary keys and relations. With that it can generate records on its own, respecting lengths, unique keys and relations to other tables, or describe the structure in a JSON template so that an AI coding assistant, which does read your source code, writes data that matches the business the extension serves. Both paths end in the same place: the records are inserted in the current company.

Key scenarios
- Fill a sandbox in seconds - One showroom per extension, choose the record count per table and generate
- Realistic demos - Export the template and the AI instructions, and import back data that looks like a real customer
- No dependencies - Tables and fields are read at runtime, no reference to the target extension in app.json
- Any table - Add standard tables (customers, items...) next to the custom ones when the extension needs them
- Safe relations - Values that do not exist in a related table are replaced by existing records of the company
- Repeatable - Importing the same file twice skips the records that already exist
- Assisted Setup integration - Showrooms are created with a step-by-step wizard from the Assisted Setup page

---

# How it works

| Concept | What it is |
|---|---|
| **Showroom** | A demo data set: a code, the extension, a use case and some options. |
| **Showroom table** | A table to fill, the number of records you want and what those records represent. |
| **Showroom field** | A field of the table with its type, length, primary key and relation, and a generation rule. |

When you add a table, Showroom reads all its fields from the metadata. Each field has a **Rule**:
- **Auto** builds the value from the type, length and relation of the field.
- **Fixed Value** writes the same value in every record.
- **Skip** leaves the field untouched. Fields that cannot hold generated values (BLOB, Media, RecordID, DateFormula...) get this rule automatically.

Each field also has a **Hint for AI**, a free text that tells the assistant what to write there, for example *Spanish car plates* or *amounts between 100 and 500*.

Two options on the showroom control how records are written:
- **Validate Fields** runs the OnValidate triggers of the extension, as if the user typed the values. Primary key fields are never validated, because their triggers usually check number series.
- **Fill Missing Relations** replaces a value that does not exist in the related table by a record created in the same run or, if there is none, by a random existing record of that table. With it, a line that refers to a posting group or a customer always points to a real one.

## Generate data in Business Central (no AI)
1. Open **Assisted Setup** and choose **Create a Showroom**, or choose **New Showroom Step by Step** on the **Showrooms** page.
2. Choose the extension first. The code and the description of the showroom are taken from its name, for example `WAYPOINTCONFIGURABLE` for *Waypoint – Configurable Wizard for BC*; you can change them before going on.
3. Describe the use case. All the tables of the extension are proposed with 10 records each.
4. Review the tables: change the record count, remove what you do not need, add other tables, skip or fix fields.
5. Choose **Generate the data now** and **Finish**. You can run **Generate Data** again later from the **Showrooms** page.

Generated values follow the field: codes like `VEH-0001` built from the table caption, texts from the field caption, dates around the work date, random decimals, options among the values of the enum and relations taken from existing records. Keys are made unique; records are inserted in the order of the tables, so put the tables others depend on first.

## Generate data with AI
Showroom does not know what your extension is for, but your AI coding assistant does. **Generate with AI** on the **Showrooms** page opens a page with the steps, a privacy and AI costs notice, the instructions for the assistant and its actions:
- **Export Template** downloads `showroom-data.json`: the tables of the showroom with the record count of each one, their fields with name, type, length, primary key, related table, option members, rule and hint, and an empty `records` array per table. The `_help` section explains the format.
- **Export AI Instructions** downloads `showroom-prompt.md`. The instructions are generic for any AL extension: read the use case and the source code to understand the business, create exactly the requested number of records per table, respect types, lengths, unique keys and relations, follow the hints, and return a valid JSON.

Then:
1. Save both files in the root folder of the AL project of the extension.
2. Ask GitHub Copilot, Claude Code or any assistant that can read the project to follow `showroom-prompt.md`.
3. Import the completed `showroom-data.json` with **Import Data**, in a sandbox or test company.

On import the records are written through the same rules as the generator: fixed values are applied, missing relations are filled when the option is on, and records whose key already exists are skipped. A file imported in an environment where the showroom does not exist creates it, so the same file serves several sandboxes.

Showroom does not send anything outside Business Central and does not connect to any AI service. The template only contains metadata and the texts you wrote, never business records. The cost of the AI assistant, its terms and the data it produces are the responsibility of the user.

---

# Tips
- Type **Showroom** in the Business Central search to get started.
- Assign the **SHR Showroom** permission set to the users who create showrooms. Records are inserted with the user's own permissions on the target tables.
- Generate data only in sandbox or test companies. Showroom does not delete the records it creates.
- Object ID range: 88900-88999.
- Translations: English and Spanish (es-ES and es-ES_tradnl).
- Requires Business Central 28 or later.

# How to install a Per Tenant Extension (.app file) in Business Central

1. Open **Extension Management** from the Search.
2. Choose **Upload Extension**, select the `.app` file and choose **Open**.
3. Choose **Deploy**, accept the terms if prompted and confirm.
4. Wait until the status changes to **Installed**.

---

# Contributing
Issues and pull requests are welcome. Please read the [Code of Conduct](CODE_OF_CONDUCT.md) first.
