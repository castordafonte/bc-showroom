# Showroom – Demo Data Generator for BC: user manual

Showroom creates demo data for any Business Central extension. Its main feature is **AI import**: your AI coding assistant reads the source code of the extension, writes data that makes sense for the business, and you import it. Use it in a sandbox or test company.

The example is **Equipment Rental Sample**, a small extension for a construction equipment rental company: rental setup, equipment categories, equipment and rental contracts.

## 1. Create a showroom

Search for **Showroom Demos** and choose to create one with the wizard.

![Welcome](img/welcome.jpg)

Choose the installed extension.

![Choose the extension](img/extension.jpg)

Describe the business scenario. This text guides the assistant.

![Use case](img/describe.jpg)

Review the tables of the extension and how many records you want in each one.

![Tables](img/tables.jpg)

Keep **Download the template and the AI instructions** and choose **Finish**.

![Generation options](img/generate.jpg)

## 2. Ask your AI assistant

From the showroom, **Generate with AI** shows the whole process: export `showroom-data.json` and `showroom-prompt.md`, and save both in the root folder of the AL project of the extension. Business Central sends nothing to any AI service.

![Generate with AI](img/ai.jpg)

Open your AI coding assistant in that project and ask:

> Follow the instructions in showroom-prompt.md

It reads the source code and fills in the records: equipment with its category and daily rate, contracts with valid dates and rates that match the equipment.

## 3. Import the data

Choose **Import Data** and select the completed `showroom-data.json`.

![Import result](img/result.jpg)

References to standard tables that the file leaves out, such as the customer of a contract, are filled with existing records.

![Equipment categories](img/categories.jpg)

![Rental equipment](img/equipment.jpg)

![Rental contracts](img/contracts.jpg)

## 4. Manage the showroom

**Results > Generation Log** explains any value that could not be written, and **Results > Delete Generated Data** removes what the showroom created. **Generate Basic Data (No AI)** fills simple tables without an assistant.

![Showroom card](img/card.jpg)
