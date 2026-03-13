# SysMLv2 PoC 環境構成

## 1. 目的

SysMLv2のパイロット実装を利用し、以下を実験・検証する最小構成のPoC環境を構築する。

- **モデルリポジトリの構築と運用**: SysMLv2 API Servicesを使ったモデルの永続化
- **REST APIの実験**: SysMLv2 REST/HTTP APIを通じたモデルのCRUD操作
- **Jupyterによるモデリング**: SysMLv2 Jupyter Kernelを使ったインタラクティブなモデル作成
- **API連携パターンの理解**: API Cookbookのレシピを実行し、APIの利用パターンを習得

## 2. 公式リポジトリ構成（Systems-Modeling）

| リポジトリ | 役割 | 最新リリース |
|---|---|---|
| [SysML-v2-Release](https://github.com/Systems-Modeling/SysML-v2-Release) | 統合リリース（仕様書・ライブラリ・インストーラ） | 2026-02 |
| [SysML-v2-Pilot-Implementation](https://github.com/Systems-Modeling/SysML-v2-Pilot-Implementation) | パイロット実装（パーサ・エディタ・Jupyter Kernel） | 2026-02 |
| [SysML-v2-API-Services](https://github.com/Systems-Modeling/SysML-v2-API-Services) | REST/HTTP APIサーバー（Play Framework + PostgreSQL） | 2025-02 |
| [SysML-v2-API-Cookbook](https://github.com/Systems-Modeling/SysML-v2-API-Cookbook) | APIレシピ集（Jupyter Notebook） | 2025-02 |

## 3. PoC 最小構成

### 3.1 アーキテクチャ概要

```
┌─────────────────────────────────────────────────────┐
│  Client Layer                                       │
│  ┌──────────────┐  ┌──────────────┐                 │
│  │ Jupyter Lab  │  │  curl /      │                 │
│  │ + SysML v2   │  │  Postman /   │                 │
│  │   Kernel     │  │  Python      │                 │
│  └──────┬───────┘  └──────┬───────┘                 │
│         │                 │                         │
│         ▼                 ▼                         │
│  ┌─────────────────────────────────┐                │
│  │  SysML v2 API Services         │                │
│  │  (Play Framework)              │                │
│  │  localhost:9000                 │                │
│  │  - REST/HTTP API               │                │
│  │  - Swagger UI (/docs/)         │                │
│  └──────────────┬─────────────────┘                │
│                 │                                   │
│  ┌──────────────▼─────────────────┐                │
│  │  PostgreSQL                    │                │
│  │  (Docker Container)            │                │
│  │  localhost:5432                 │                │
│  │  DB: sysml2                    │                │
│  └────────────────────────────────┘                │
└─────────────────────────────────────────────────────┘
```

### 3.2 コンポーネント一覧

| # | コンポーネント | 実現方法 | 必須/任意 |
|---|---|---|---|
| 1 | PostgreSQL | Docker コンテナ | **必須** |
| 2 | SysML v2 API Services | ローカルビルド (sbt run) | **必須** |
| 3 | Jupyter Lab + SysML Kernel | conda + install.sh | 任意（推奨） |
| 4 | API Cookbook Notebooks | git clone | 任意（推奨） |
| 5 | SysML v2 標準ライブラリ | SysML-v2-Release 同梱 | 任意 |

### 3.3 前提条件（ローカル環境）

- **OS**: macOS（本PoC環境）
- **Docker**: Docker Desktop インストール済み
- **Java**: JDK 11（API Services用）& JDK 21+（Jupyter Kernel用）
- **sbt**: Scala Build Tool（API Servicesビルド用）
- **conda**: Miniconda / Anaconda（Jupyter環境用）
- **Git**: リポジトリクローン用

## 4. セットアップ手順

> **各Phaseの詳細な手順書（用語解説・トラブルシュート付き）**:
> - [Phase 1: モデルリポジトリの構築と REST API の基本動作確認](./phase1.md)
> - [Phase 2: Jupyter 環境の構築とインタラクティブなモデリング](./phase2.md)

### Phase 1: モデルリポジトリ（API Services + PostgreSQL）

#### Step 1: PostgreSQL を Docker で起動

```bash
docker run --name sysml2-postgres \
  -p 5432:5432 \
  -e POSTGRES_PASSWORD=mysecretpassword \
  -e POSTGRES_DB=sysml2 \
  -d postgres
```

接続情報:
- Host: `localhost`
- Port: `5432`
- User: `postgres`
- Password: `mysecretpassword`
- Database: `sysml2`

#### Step 2: API Services のクローンとビルド

```bash
cd /Users/yusukemm/Developer/SysML/SysMLv2-poc
git clone https://github.com/Systems-Modeling/SysML-v2-API-Services.git
cd SysML-v2-API-Services
git checkout 2025-02  # 最新安定リリースタグ
sbt clean
sbt run
```

起動確認: `http://localhost:9000/docs/` でSwagger UIが表示されること

#### Step 3: 動作確認（REST API）

```bash
# プロジェクト一覧取得
curl -s http://localhost:9000/projects | python3 -m json.tool

# プロジェクト作成
curl -s -X POST http://localhost:9000/projects \
  -H "Content-Type: application/json" \
  -d '{"@type": "Project", "name": "PoC Test Project"}' | python3 -m json.tool
```

### Phase 2: Jupyter 環境（任意・推奨）

#### Step 4: SysML v2 Release のクローン

```bash
cd /Users/yusukemm/Developer/SysML/SysMLv2-poc
git clone https://github.com/Systems-Modeling/SysML-v2-Release.git
cd SysML-v2-Release/install/jupyter
chmod +x ./install.sh
./install.sh
```

#### Step 5: API Cookbook のクローン

```bash
cd /Users/yusukemm/Developer/SysML/SysMLv2-poc
git clone https://github.com/Systems-Modeling/SysML-v2-API-Cookbook.git
```

#### Step 6: JupyterLab 起動

```bash
cd /Users/yusukemm/Developer/SysML/SysMLv2-poc
jupyter lab
```

## 5. 確認項目チェックリスト

### Phase 1: モデルリポジトリ基本動作

| # | 確認項目 | 確認方法 | 状態 |
|---|---|---|---|
| 1.1 | PostgreSQL コンテナ起動 | `docker ps` で確認 | ⬜ |
| 1.2 | API Services 起動 | `http://localhost:9000/docs/` アクセス | ⬜ |
| 1.3 | Swagger UI 表示 | ブラウザでAPI一覧確認 | ⬜ |
| 1.4 | Project 作成 (POST /projects) | curl で201応答確認 | ⬜ |
| 1.5 | Project 取得 (GET /projects) | curl で作成済みProject確認 | ⬜ |
| 1.6 | Project 個別取得 (GET /projects/{id}) | 作成したProjectのID指定で取得 | ⬜ |

### Phase 2: CRUD操作

| # | 確認項目 | 確認方法 | 状態 |
|---|---|---|---|
| 2.1 | Commit 作成 (POST /projects/{id}/commits) | JSON Bodyで要素含むCommit | ⬜ |
| 2.2 | Element 取得 (GET /projects/{id}/commits/{id}/elements) | Commit内の要素一覧 | ⬜ |
| 2.3 | Branch 作成 | POST /projects/{id}/branches | ⬜ |
| 2.4 | Tag 作成 | POST /projects/{id}/tags | ⬜ |
| 2.5 | Element 更新 | 新Commitで要素変更 | ⬜ |
| 2.6 | Query 実行 | POST /projects/{id}/queries | ⬜ |

### Phase 3: Jupyter 連携

| # | 確認項目 | 確認方法 | 状態 |
|---|---|---|---|
| 3.1 | SysML Kernel 認識 | JupyterLab で SysML v2 カーネル選択可能 | ⬜ |
| 3.2 | SysML モデル記述 | `part def Vehicle;` 等の基本構文 | ⬜ |
| 3.3 | %publish コマンド | Jupyter からリポジトリにモデル公開 | ⬜ |
| 3.4 | Cookbook 実行 | Project_Commit_Branch_Tag_Recipe.ipynb 実行 | ⬜ |

### Phase 4: 応用パターン

| # | 確認項目 | 確認方法 | 状態 |
|---|---|---|---|
| 4.1 | Python スクリプトからAPI呼び出し | requests ライブラリでCRUD | ⬜ |
| 4.2 | モデル分解ナビゲーション | Req_Str_Beh_Decomposition_Recipe 実行 | ⬜ |
| 4.3 | Element CRUD レシピ | Element_Create_Update_Delete.ipynb 実行 | ⬜ |
| 4.4 | 所有要素取得 | Element_Owned_Elements.ipynb 実行 | ⬜ |

## 6. ディレクトリ構成（PoC）

```
SysMLv2-poc/
├── pos構成.md                      # 本ドキュメント
├── docker-compose.yml              # PostgreSQL + API Services 構成（検討中）
├── SysML-v2-API-Services/          # git clone（API サーバー）
├── SysML-v2-Release/               # git clone（リリースパッケージ）
├── SysML-v2-API-Cookbook/           # git clone（APIレシピ）
├── notebooks/                      # 自作ノートブック
│   └── 01_basic_api_test.ipynb     # REST API 基本確認用
├── scripts/                        # 自作スクリプト
│   ├── setup.sh                    # 環境セットアップスクリプト
│   └── api_test.py                 # Python API テストスクリプト
└── models/                         # 自作 SysML モデル
    └── vehicle.sysml               # サンプルモデル
```

## 7. リスク・検討事項

| # | 項目 | 内容 | 対策 |
|---|---|---|---|
| 1 | Java バージョン競合 | API Services は JDK 11、Jupyter は JDK 21+ | JAVA_HOME を切り替え or jenv 利用 |
| 2 | sbt ビルド時間 | 初回ビルドに数分〜十数分かかる | 初回のみ。2回目以降は差分ビルド |
| 3 | PostgreSQL データ永続化 | Docker コンテナ削除でデータ消失 | Docker Volume の利用を検討 |
| 4 | API Services バージョン | 最新は 2025-02（Pilot Implementation は 2026-02） | バージョン互換性を確認 |

## 8. 次のステップ

1. [ ] Phase 1 のセットアップ実施（PostgreSQL + API Services）
2. [ ] REST API の基本動作確認
3. [ ] Phase 2 のセットアップ実施（Jupyter 環境）
4. [ ] Cookbook レシピの実行と理解
5. [ ] 独自のモデリングユースケースの実験