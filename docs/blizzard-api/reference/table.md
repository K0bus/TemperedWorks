---
title: Ref API - table
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LuaTableExtensions` (namespace `table`) : 12 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `table.contains(table, value) -> containsValue`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if any value in the table compares equal to the specified value.
- Arguments : table: table; value: any?
- Retours : containsValue: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `table.count(table) -> count`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the number of entries in the table.
- Arguments : table: table
- Retours : count: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenLuaTableHasSecretKeys

### `table.create(arraySizeHint, nodeSizeHint) -> table`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Creates an empty table with storage preallocated for the specified number of array and non-array entries.
- Arguments : arraySizeHint: number; nodeSizeHint: number = 0
- Retours : table: table
- Restrictions : SecretArguments=AllowedWhenUntainted

### `table.indexof(table, value) -> index`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the first integer index whose value compares equal to the specified value, searching consecutively from index 1 until the first nil value.
- Arguments : table: table; value: any?
- Retours : index: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `table.freeze(table) -> frozen`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Marks a supplied table as frozen, preventing any modifications to its contents, or replacement of its metatable. If the table has a pre-existing metatable with a '__newindex' table or function, assignments will pass through without raising errors. For tainted code, only tables created by the same addon making this function call are permitted to be frozen.
- Arguments : table: table
- Retours : frozen: table
- Restrictions : SecretArguments=AllowedWhenUntainted

### `table.keys(table) -> keys`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns an array containing the keys of the specified table.
- Arguments : table: table
- Retours : keys: any
- Restrictions : SecretArguments=AllowedWhenUntainted

### `table.getcountinfo(table) -> numEntries, numPositiveIntegerKeys, maxPositiveIntegerKey`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns detailed information about the number and distribution of entries in the table.
- Arguments : table: table
- Retours : numEntries: number; numPositiveIntegerKeys: number; maxPositiveIntegerKey: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenLuaTableHasSecretKeys

### `table.values(table) -> values`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns an array containing the values of the specified table.
- Arguments : table: table
- Retours : values: any
- Restrictions : SecretArguments=AllowedWhenUntainted

### `table.isempty(table) -> empty`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if the table contains no entries.
- Arguments : table: table
- Retours : empty: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenLuaTableHasSecretKeys

### `table.isfrozen(table) -> frozen`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if a table has been marked as frozen.
- Arguments : table: table
- Retours : frozen: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `table.removeunordered(table, index) -> value`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Removes the value at the specified integer index by replacing it with the last value in the array and shortening the array by one element. The order of values in the array is not preserved.
- Arguments : table: table; index: number?
- Retours : value: any?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `table.removevalue(table, value) -> removedCount`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Removes all values equal to the specified value from the array portion of a table.
- Arguments : table: table; value: any?
- Retours : removedCount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

