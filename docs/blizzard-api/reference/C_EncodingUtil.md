---
title: Ref API - C_EncodingUtil
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `EncodingUtil` (namespace `C_EncodingUtil`) : 10 fonctions, 0 evenements, 5 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_EncodingUtil.CompressString(source, method, level) -> output`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CooldownViewer)
- Arguments : source: stringView; method: CompressionMethod = Deflate; level: CompressionLevel = Default
- Retours : output: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EncodingUtil.DecodeBase64(source, variant) -> output`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXMLBase, CooldownViewer)
- Arguments : source: stringView; variant: Base64Variant = Standard
- Retours : output: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EncodingUtil.DecodeHex(source) -> output`
- Statut : **verifie en jeu : present**
- Arguments : source: string
- Retours : output: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EncodingUtil.DecompressString(source, method) -> output`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CooldownViewer)
- Arguments : source: stringView; method: CompressionMethod = Deflate
- Retours : output: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EncodingUtil.DeserializeCBOR(source) -> value`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXMLBase, CooldownViewer)
- Arguments : source: stringView
- Retours : value: LuaValueVariant?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncodingUtil.DeserializeJSON(source) -> value`
- Statut : **verifie en jeu : present**
- Arguments : source: string
- Retours : value: LuaValueVariant?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncodingUtil.EncodeBase64(source, variant) -> output`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXMLBase, CooldownViewer)
- Arguments : source: stringView; variant: Base64Variant = Standard
- Retours : output: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EncodingUtil.EncodeHex(source) -> output`
- Statut : **verifie en jeu : present**
- Arguments : source: stringView
- Retours : output: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EncodingUtil.SerializeCBOR(value, options) -> output`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXMLBase, CooldownViewer)
- Arguments : value: LuaValueVariant?; options: CBORSerializationOptions?
- Retours : output: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncodingUtil.SerializeJSON(value, options) -> output`
- Statut : **verifie en jeu : present**
- Arguments : value: LuaValueVariant?; options: JSONSerializationOptions?
- Retours : output: string
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `Base64Variant` (Enumeration)
- Valeurs : Standard=0, StandardUrlSafe=1

### `CompressionLevel` (Enumeration)
- Valeurs : Default=0, OptimizeForSpeed=1, OptimizeForSize=2

### `CompressionMethod` (Enumeration)
- Valeurs : Deflate=0, Zlib=1, Gzip=2

### `CBORSerializationOptions` (Structure)
- Champs : ignoreSerializationErrors: bool = False

### `JSONSerializationOptions` (Structure)
- Champs : ignoreSerializationErrors: bool = False

