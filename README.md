# API Tools - consult / research

Claude SonnetとPerplexity Deep Researchを使った壁打ち・調査ツール。

## 特徴

- **envファイル管理**: APIキーを`~/.config/api-tools/.env`で一元管理
- **エラーハンドリング**: HTTP状態コード別の適切なエラーメッセージ
- **軽量**: bash + curl + jq のみ依存

## クイックインストール

```bash
./install.sh
```

対話的にAPIキーを設定できる。

## 手動インストール

### 1. 依存パッケージ

```bash
# Mac
brew install curl jq

# Debian/Ubuntu
sudo apt install curl jq
```

### 2. スクリプト配置

```bash
mkdir -p ~/.local/bin
cp consult research ~/.local/bin/
chmod +x ~/.local/bin/consult ~/.local/bin/research
```

### 3. PATH設定

`~/.bashrc` or `~/.zshrc`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

### 4. APIキー設定

```bash
mkdir -p ~/.config/api-tools
cat > ~/.config/api-tools/.env << 'EOF'
ANTHROPIC_API_KEY="sk-ant-api03-xxxxx"
PERPLEXITY_API_KEY="pplx-xxxxx"
EOF
chmod 600 ~/.config/api-tools/.env
```

## ファイル構成

```
~/.local/bin/
├── consult           # 壁打ちスクリプト
└── research          # Deep Researchスクリプト

~/.config/api-tools/
└── .env              # APIキー (mode 600)
```

## 使い方

### consult (壁打ち)

```bash
# 基本
consult "Rustの所有権について説明して"

# モデル指定
consult -m opus "複雑な設計相談"
consult -m haiku "簡単な質問"

# パイプ入力
cat error.log | consult "エラーの原因は?"

# 引数 + stdin
cat main.rs | consult "このコードをレビューして"
```

### research (検索・調査)

```bash
# 軽い検索 (デフォルト、~$0.01-0.05/回)
research "TypeScript 5.4 新機能"

# Deep Research (徹底調査、~$0.15-0.50/回)
research -d "2024年のKubernetesセキュリティベストプラクティス"

# 引用元非表示
research -q "調査内容"
```

## オプション

### consult

| オプション | 説明 | デフォルト |
|------------|------|------------|
| `-m, --model` | sonnet / opus / haiku | sonnet |
| `-t, --tokens` | 最大トークン数 | 8192 |
| `-h, --help` | ヘルプ | - |
| `-v, --version` | バージョン | - |

### research

| オプション | 説明 | デフォルト |
|------------|------|------------|
| `-d, --deep` | Deep Research (徹底調査) | - |
| `-m, --model` | sonar / deep / reasoning | sonar |
| `-q, --quiet` | 引用元を非表示 | 表示 |
| `-h, --help` | ヘルプ | - |
| `-v, --version` | バージョン | - |

## 終了コード

| コード | 意味 |
|--------|------|
| 0 | 成功 |
| 1 | 一般エラー |
| 2 | 引数エラー |
| 3 | APIキー未設定/認証エラー |
| 4 | APIエラー |
| 5 | ネットワークエラー |

## 環境変数

スクリプトは自動的に `~/.config/api-tools/.env` を読み込む。

環境変数で直接設定することも可能:

```bash
export ANTHROPIC_API_KEY="sk-ant-..."
export PERPLEXITY_API_KEY="pplx-..."
```

### カスタマイズ用

| 変数 | 説明 |
|------|------|
| `CONSULT_MODEL` | consultのデフォルトモデル |
| `CONSULT_MAX_TOKENS` | consultのデフォルトトークン数 |
| `RESEARCH_MODEL` | researchのデフォルトモデル |
| `XDG_CONFIG_HOME` | 設定ディレクトリのベース |

## 費用目安

| コマンド | モデル | 費用/回 |
|----------|--------|---------|
| consult | sonnet | ~$0.01-0.05 |
| consult | opus | ~$0.05-0.20 |
| consult | haiku | ~$0.001-0.01 |
| research | deep | ~$0.15-0.50 |
| research | sonar | ~$0.01-0.05 |

## トラブルシューティング

### "ANTHROPIC_API_KEY is not set"

```bash
# .envファイルを確認
cat ~/.config/api-tools/.env

# パーミッション確認
ls -la ~/.config/api-tools/.env
# → -rw------- であること
```

### "Rate limited"

短時間に大量リクエストを送りすぎ。少し待ってから再試行。

### "Access denied (Pro subscription required)"

Perplexity Deep Researchは Pro契約 ($20/月) が必要。
`research -m sonar` なら無料枠で使用可能。

## APIキーの取得

- Anthropic: https://console.anthropic.com/settings/keys
- Perplexity: https://www.perplexity.ai/settings/api

## ライセンス

MIT
