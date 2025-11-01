# Contributing to sqlcipher-wasm

Thank you for your interest in contributing to sqlcipher-wasm! We welcome contributions from the community.

## Development Setup

### Prerequisites

This project uses NixOS for reproducible builds. You'll need:

- Nix package manager installed
- direnv (recommended for automatic environment loading)

### Getting Started

1. **Clone the repository:**
   ```bash
   git clone https://github.com/7mind/sqlcipher-wasm.git
   cd sqlcipher-wasm
   ```

2. **Enable direnv (if installed):**
   ```bash
   direnv allow
   ```

   Or manually enter the Nix shell:
   ```bash
   nix develop
   ```

3. **Build the project:**
   ```bash
   npm run build
   # or
   ./build-all.sh
   ```

4. **Run tests:**
   ```bash
   npm test
   ```

## Project Structure

```
sqlcipher-wasm/
├── src/                    # Source code
│   ├── create_db.cpp      # Native database creator
│   └── sqlcipher_wasm.cpp # WebAssembly bindings
├── dist/                   # NPM distribution files
│   ├── sqlcipher.js       # Generated WASM loader
│   ├── sqlcipher.wasm     # Generated WASM module
│   └── sqlcipher.d.ts     # TypeScript definitions
├── build/                  # Build artifacts (not committed)
├── vendor/                 # Third-party sources (not committed)
├── test/                   # Test files
├── www/                    # Browser test application
└── flake.nix              # Nix environment definition
```

## Build Process

The build consists of several steps:

1. **OpenSSL for WebAssembly** (`./build-openssl.sh`)
   - Downloads and compiles OpenSSL 3.x for WASM target

2. **SQLCipher Amalgamation** (`./build-sqlcipher.sh`)
   - Downloads SQLCipher and generates amalgamation with OpenSSL crypto

3. **Native Tools** (`./build-native-tools.sh`)
   - Compiles native database creator for testing

4. **WebAssembly Module** (`./build-wasm.sh`)
   - Compiles SQLCipher + OpenSSL to WASM
   - Creates JavaScript bindings with Emscripten

## Making Changes

### Code Style

- **C++**: Follow the existing style in the codebase
- **JavaScript/TypeScript**: Use ES6+ modern syntax
- **Shell scripts**: Use bash with `set -e` for safety

### Commit Messages

Use clear, descriptive commit messages:

```
Short summary (50 chars or less)

More detailed explanation if needed. Wrap at 72 characters.

- Bullet points are okay
- Use present tense ("Add feature" not "Added feature")
- Reference issues: "Fixes #123" or "Relates to #456"
```

### Testing

Before submitting a PR:

1. **Run the complete test:**
   ```bash
   ./test-complete.sh
   ```

2. **Test in browser:**
   ```bash
   ./serve.sh
   # Open http://localhost:8000 and verify functionality
   ```

3. **Verify TypeScript types:**
   ```bash
   # If you have TypeScript installed
   tsc --noEmit dist/sqlcipher.d.ts
   ```

## Pull Request Process

1. **Fork the repository** and create a branch from `main`

2. **Make your changes** with clear, focused commits

3. **Update documentation** if needed:
   - Update README.md for user-facing changes
   - Update TypeScript definitions for API changes
   - Add comments to complex code

4. **Test thoroughly:**
   - Run `./test-complete.sh`
   - Test in multiple browsers if relevant
   - Verify no regressions

5. **Submit PR** with:
   - Clear description of changes
   - Motivation/reasoning
   - Testing done
   - Screenshots if applicable (for UI changes)

6. **Address review feedback** promptly

## Reporting Issues

When reporting issues, please include:

- **Environment:**
  - Browser (name + version) or Node.js version
  - Operating system
  - Package version (`npm ls @7mind.io/sqlcipher-wasm`)

- **Steps to reproduce:**
  - Minimal code example
  - Expected behavior
  - Actual behavior

- **Additional context:**
  - Error messages (full stack traces)
  - Browser console output
  - Network errors (if applicable)

## Feature Requests

We welcome feature requests! Please:

1. **Check existing issues** to avoid duplicates
2. **Describe the use case** clearly
3. **Explain the benefit** to users
4. **Provide examples** if possible

## Code of Conduct

### Our Standards

- Be respectful and inclusive
- Welcome newcomers and help them learn
- Focus on what's best for the community
- Show empathy towards others

### Unacceptable Behavior

- Harassment or discriminatory language
- Trolling or insulting comments
- Publishing others' private information
- Other conduct inappropriate in a professional setting

## Questions?

- Open an issue for questions about the project
- Check existing documentation in README.md
- Look at example code in the `www/` directory

## License

By contributing, you agree that your contributions will be licensed under the BSD 3-Clause License.

Thank you for contributing! 🎉
