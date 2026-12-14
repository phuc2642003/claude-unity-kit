# Blueprint data (CSV)

Game design data lives in the GD Google sheet, exported to CSV (the project's `CLAUDE.md` names the folder and the path
helper). The BlueprintFlow framework is in `Assets/V-GameFoundation/Scripts/Services/BlueprintService`.

**Flow:** CSV → blueprint reader (loaded once at boot) → conversion to domain types → services.

## The sheet is the source of truth

- A sheet re-export overwrites the CSV and drops local-only columns. A new column or table must be added to the sheet
  too: tell the user which sheet / column / values to add.
- Keep CRLF line endings in CSV files.

## Choose the type to match the table's shape

- `GenericBlueprintReaderByRow<TKey, TRecord>`: a table with one row per id. The record class has
  `[CsvHeaderKey("Id")]`, and its properties are named exactly like the CSV columns.
- Sub-rows (rows below a record whose key is empty) are read into a `BlueprintByRow<TEntry>` property of the record.
- `GenericBlueprintReaderByCol`: `Key,Value` config tables. One property per key.

## Naming and registration

- `[BlueprintReader("Name")]` takes the CSV file name.
- Every reader is registered as a singleton automatically, by reflection in `BlueprintsInstaller`: never register one by
  hand.

## Records only carry data

- `{ get; set; }` properties: no logic, no Unity references.
- An optional column is a nullable type (`long?`, `float?`) with the default applied in the conversion.
- An asset is stored as its Addressable address or sprite name, not a reference.

## Convert at the boundary

- The reader gets a `ToDefs()` / `ToSpecs()` / `Build...()` method that turns records into immutable domain types.
- The domain types are built once, in Root, by the owning module's installer (e.g.
  `builder.Register<IItemCatalog>(r => new ItemCatalog(r.Resolve<ItemBlueprint>().ToDefs()), Lifetime.Singleton)`), and
  gameplay and UI code depends on them, not on records. Readers are re-read into the same Root instances, so the built
  data stays valid across reboots. A type used by one owner only is built by that owner, not registered.
- Older services that inject blueprints directly: do not add more of these. When touching one, move it toward a domain
  type if the change is small enough; otherwise leave it as it is.

## Validate in the conversion, fail at boot

- Collect every error of the table, then throw one `InvalidDataException` naming the blueprint, the row and the problem.
- Never fall back silently to a default for bad data.

## Blueprints are read-only at runtime

Never mutate a reader or a record. Runtime state belongs to services and the save data.

## CSV or ScriptableObject

- CSV for numbers and tables that GD tunes: stats, levels, rewards, spawns, drops.
- A ScriptableObject for asset references and content set up in the Editor.
- Join the two by id. Do not copy the same value into both.

## Test against the real data

EditMode tests load the real CSV with `reader.DeserializeFromCsv(File.ReadAllText(<path of the CSV>))` and check the
conversion and validation. A new table or conversion gets such a test.

- A test on the real data checks that it loads and is valid (ids exist, ranges sane), **never a tuned value**: GD
  retunes the sheet and the test would break for no bug.
- A mechanism (every N seconds, each enemy hit once) is tested on data the test builds itself. A number copied from the
  sheet into a test is deleted.
