# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## プロジェクト概要

sagaxはCLI壁打ち・調査ツール群。Claude APIとPerplexity APIを使ってターミナルから質問・調査ができる。

- **consult**: Claude Sonnet/Opus/Haikuを使った壁打ちツール
- **research**: Perplexity APIを使った検索・調査ツール

## 技術スタック

- 言語: Bash
- 依存: curl, jq のみ
- 設定: `~/.config/api-tools/.env`

## ファイル構成

```
consult      # Claude壁打ちスクリプト
research     # Perplexity検索スクリプト
install.sh   # 対話式インストーラ
```

## 開発コマンド

### テスト実行

```bash
# 基本的な動作確認
./consult --help
./research --help

# APIキー設定済みなら実際のリクエスト
./consult "テスト質問"
./research "テスト検索"
```

### シェルスクリプトの静的解析

```bash
shellcheck consult research install.sh
```

## コード構造パターン

両スクリプトは同じ構造を持つ:

1. **定数定義**: API endpoint、モデル名、バージョン
2. **環境読み込み**: `~/.config/api-tools/.env` をsource
3. **関数群**: `err()`, `info()`, `usage()`, `resolve_model()`, `validate_env()`, `parse_args()`, `read_query()`, `build_request()`, `call_api()`
4. **main()**: 引数パース → 環境検証 → クエリ読み込み → API呼び出し

### 終了コード規則

| コード | 意味 |
|--------|------|
| 0 | 成功 |
| 1 | 一般エラー |
| 2 | 引数エラー |
| 3 | APIキー未設定/認証エラー |
| 4 | APIエラー |
| 5 | ネットワークエラー |

## API設定

APIキーは `~/.config/api-tools/.env` に保存:

```bash
ANTHROPIC_API_KEY="sk-ant-..."
PERPLEXITY_API_KEY="pplx-..."
```

## モデル対応表

### consult
- `sonnet` / `s`: claude-sonnet-4-5-20250929
- `opus` / `o`: claude-opus-4-5-20251101
- `haiku` / `h`: claude-haiku-4-5-20251001

### research
- `sonar` / `s`: sonar (デフォルト、軽量検索)
- `deep` / `d`: sonar-deep-research (徹底調査)
- `reasoning` / `r`: sonar-reasoning
