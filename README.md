# k-io-buffer

English | [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![Version](https://img.shields.io/badge/version-v0.2.2-1d4ed8.svg)](CHANGELOG.md) [![E2E Coverage](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![TLC Verified](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md) [![vs Rust](https://img.shields.io/badge/vs%20Rust%20O3%20LTO-1.49x%20faster-ea580c.svg)](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md)

**K0001** · Pure-K **有界字节缓冲** library (`基础库 / 字节与流`) for the [Kense K Language Ecosystem](https://github.com/kense-labs/kense/tree/main/ecosystem).

## Overview

定长环形缓冲。写入整段成功或不改状态，读取按 FIFO 顺序，容量不超过 4096。支持 `create`、`write`、`read`、`peek`、`skip`、`clear`、`len`、`available`、`is_empty` 与 `is_full`。

## Architecture

- **Single-Module Facade**: [`io_buffer.k`](io_buffer.k) (`namespace io_buffer;`) provides the complete self-contained pure-K implementation.
- **Zero Native/FFI Dependencies**: 100% pure K (`>=0.8.5`), offline-lockable via `k.kcl` + `k.lock`.

## Installation & Usage

Install via the K package manager (`k >= 0.8.5`) with SemVer range resolution:

```sh
k add kense-labs/k-io-buffer --version "^0.2.2"
k lock
k audit
```

Import the root module in your K source file:

```k
import io_buffer;
```

See [`tests/e2e.k`](tests/e2e.k) for complete runnable end-to-end examples covering normal flows, error diagnostics, and isolated replay.

## Verification & Quality Gates

| Gate | Status | Evidence |
| --- | --- | --- |
| Pure-K Purity | **PASS** (zero FFI / foreign code) | [`io_buffer.k`](io_buffer.k) |
| End-to-End Tests | **PASS** (**100.00%** `.k` line coverage via `clang --coverage` + `llvm-cov`) | [`tests/e2e.k`](tests/e2e.k) |
| Formal Verification | **PASS x2** (440 bounded observations, TLC 1.7.4 `Prefix` & `Full`, `able-to-fail`, `escape-hatches: 0`) | [`verification/README.md`](verification/README.md) |
| Mutation Testing | **KILLED** (single-site source mutant caught with recorded counterexample) | [`verification/contract.json`](verification/contract.json) |
| Package & SemVer | **PASS** (`k lock`, `k audit`, `k build -O3 --lto --cpu=native`, `k publish --dry-run`, consumer install verified) | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| Performance vs Rust | **PASS** (**1.49× faster** than `rustc -O3 -C lto=fat -C target-cpu=native -C codegen-units=1 -C panic=abort`, bit-identical `acc`) | [`BENCHMARKS.md`](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md) |

## Performance (Apple M6, `-O3 --lto --cpu=native`)

- **Pure-K (`k v0.8.5 -O3 --lto --cpu=native`)**: `10.574 ms` (`5.29 ns/op`, 2,000,000 iterations)
- **Maximally-Optimized Rust (`rustc -C opt-level=3 -C target-cpu=native -C lto=fat -C codegen-units=1 -C panic=abort`)**: `15.752 ms` (`7.88 ns/op`)
- **Speedup**: **1.49× faster than Rust** with bit-for-bit identical checksum (`acc = 1230991808`).
- See the full 101-track methodology and receipts in [BENCHMARKS.md](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md).


Run all checks locally:

```sh
k task ci
```

Verification domain: 容量 1..8，已有 0..容量 字节，追加 0..9 字节；读回并核对全部内容。

## Versioning & Documentation

This package follows [SemVer 2.0.0](https://semver.org/) and the [K Ecosystem Versioning Policy](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md).

- [CHANGELOG](CHANGELOG.md) · [Architecture & Design](DESIGN.md) · [API Specification](API.md) · [Acceptance Criteria](ACCEPTANCE.md)

## License

Licensed under the [MIT License](LICENSE).
