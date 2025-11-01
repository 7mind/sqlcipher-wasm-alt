# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial public release
- SQLCipher 4.5.7 compiled to WebAssembly
- OpenSSL 3.0.15 crypto provider
- TypeScript definitions
- Browser support (Chrome, Firefox, Safari)
- Base64 database loading
- Query execution (SELECT statements)
- Full documentation and examples

### Features
- AES-256-CBC encryption
- PBKDF2 key derivation
- HMAC-SHA512 authentication
- Virtual filesystem support (MEMFS)
- ES6 module export
- Memory growth enabled

### Security
- Uses industry-standard OpenSSL for cryptography
- Secure key derivation with PBKDF2
- No hardcoded keys or passwords

## [1.0.0] - 2024-11-01

### Added
- Initial release of @7mind.io/sqlcipher-wasm
- Complete SQLCipher + OpenSSL WebAssembly build
- TypeScript support with full type definitions
- Browser compatibility layer
- Documentation and examples
- MIT license
- Contributing guidelines

### Technical Details
- SQLCipher: v4.5.7
- OpenSSL: v3.0.15
- Emscripten: v4.0.12
- Bundle size: ~2.6 MB (WASM + JS)
- Gzipped size: ~830 KB

[Unreleased]: https://github.com/7mind/sqlcipher-wasm/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/7mind/sqlcipher-wasm/releases/tag/v1.0.0
