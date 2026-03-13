# Phase 1: モデルリポジトリの構築と REST API の基本動作確認

## このPhaseでやること（ゴール）

「SysMLv2のモデルを保存・取得できるサーバー」をローカルPC上に立ち上げて、
**curlコマンドやPythonスクリプトから実際にAPIを叩いて動作を確認する**。

つまり、**自分のPC上にSysMLv2のモデルデータベースを作って、読み書きできるようにする**ことがゴール。

---

## 用語解説（初学者向け）

この Phase で登場する用語を先にまとめておく。

### 基盤技術の用語

| 用語 | 意味 |
|---|---|
| **REST API** | Webの仕組み（HTTP）を使ってデータをやり取りするインターフェース。URLにアクセスするとJSONデータが返ってくる。ブラウザでWebサイトを見るのと同じ仕組みで、プログラムからデータを操作できる |
| **HTTP メソッド** | REST APIで「何をしたいか」を表す動詞。`GET`=取得、`POST`=作成、`PUT`=更新、`DELETE`=削除 |
| **JSON** | データを表現するテキスト形式。`{"name": "太郎", "age": 30}` のような構造。APIのやり取りはほぼ全てJSON |
| **curl** | ターミナルからHTTPリクエストを送るコマンド。`curl http://〜` でAPIを呼べる |
| **Docker** | アプリを「コンテナ」という箱に入れて動かすツール。環境構築が `docker run` 一発でできる |
| **コンテナ** | アプリとその実行環境をまとめたパッケージ。PCの中に「小さな仮想マシン」を作るイメージ |
| **PostgreSQL** | データベース。データを保存・検索するためのソフトウェア。SysMLv2のモデルデータはここに保存される |
| **sbt** | Scala Build Tool。Scala/Java のプロジェクトをビルド（コンパイル）・実行するためのツール |
| **Play Framework** | Scala/Javaで作られたWebアプリケーション開発フレームワーク。API Servicesはこれで作られている |
| **Swagger UI** | APIの仕様書を見やすく表示するWebページ。ブラウザからAPIを試しに叩くこともできる |

### SysMLv2 の用語

| 用語 | 意味 |
|---|---|
| **SysMLv2** | システムの設計をモデルとして表現するための言語（v2は第2版）。ハードウェア・ソフトウェアを統合的に設計記述できる |
| **モデルリポジトリ** | SysMLv2のモデルデータを保存・管理するサーバー。GitHubがソースコードのリポジトリであるように、こちらはモデルのリポジトリ |
| **API Services** | SysMLv2のモデルリポジトリに対するREST APIを提供するWebアプリケーション。`SysML-v2-API-Services` リポジトリで公開されている |
| **Project** | モデルの入れ物（最上位の単位）。1つのシステム設計 = 1つのProject と考えてよい |
| **Commit** | ある時点のモデルの状態（スナップショット）。Gitのcommitと同じ概念。モデルを変更するたびに新しいCommitができる |
| **Element** | モデルの中の個々の要素。パーツ、要件、接続 などすべてElementの一種 |
| **Branch** | モデルの「分岐」。メイン作業と並行して別バージョンを作るときに使う。Gitのbranchと同じ概念 |
| **Tag** | ある時点のCommitに名前をつけたもの。「v1.0リリース」のようなマイルストーンの目印。Gitのtagと同じ概念 |

---

## 全体像（この Phase のアーキテクチャ）

```
あなたのPC
├─ ターミナル（curl / Python）  ← ここからAPIを叩く
│        │
│        ▼  HTTPリクエスト (localhost:9000)
│  ┌─────────────────────┐
│  │  API Services       │  ← SysMLv2のWebサーバー（sbt runで起動）
│  │  (Play Framework)   │
│  │  localhost:9000      │
│  └─────────┬───────────┘
│            │  SQLクエリ
│  ┌─────────▼───────────┐
│  │  PostgreSQL         │  ← データベース（Dockerコンテナで起動）
│  │  (Docker)           │
│  │  localhost:5432      │
│  └─────────────────────┘
```

- **API Services** がWebサーバーとしてHTTPリクエストを受け付ける
- モデルデータは **PostgreSQL** に保存される
- あなたは **curl** や **Python** でAPI Servicesにリクエストを送る

---

## セットアップ手順

### 前提条件の確認

以下がインストールされている必要がある。

```bash
# Docker が動くか確認
docker --version

# Java 11 が入っているか確認（API Services 用）
java -version

# sbt が入っているか確認
sbt --version

# Git が入っているか確認
git --version
```

> **もし入っていなかったら？**
> - Docker: https://www.docker.com/products/docker-desktop/
> - Java 11 (OpenJDK): https://adoptium.net/temurin/releases/?version=11
> - sbt: https://www.scala-sbt.org/download.html
> - Git: macOSなら `xcode-select --install` で入る

---

### Step 1: PostgreSQL を Docker で起動する

**何をするか**: モデルデータを保存するデータベースを起動する

```bash
docker run --name sysml2-postgres \
  -p 5432:5432 \
  -e POSTGRES_PASSWORD=mysecretpassword \
  -e POSTGRES_DB=sysml2 \
  -d postgres
```

**このコマンドの意味**:

| 部分 | 意味 |
|---|---|
| `docker run` | 新しいコンテナを作って起動する |
| `--name sysml2-postgres` | コンテナに `sysml2-postgres` という名前をつける |
| `-p 5432:5432` | PCのポート5432をコンテナのポート5432に接続する |
| `-e POSTGRES_PASSWORD=mysecretpassword` | データベースのパスワードを設定する |
| `-e POSTGRES_DB=sysml2` | `sysml2` というデータベースを自動で作る |
| `-d postgres` | バックグラウンドでPostgreSQLのイメージから起動する |

**確認方法**:
```bash
# コンテナが動いているか確認
docker ps
# → sysml2-postgres が STATUS: Up ... と表示されればOK
```

**よくあるトラブル**:
- `port is already allocated` → 既にポート5432を使っている。`docker stop sysml2-postgres && docker rm sysml2-postgres` で削除してやり直し
- `Cannot connect to the Docker daemon` → Docker Desktop が起動していない

---

### Step 2: API Services をクローンしてビルド・起動する

**何をするか**: SysMLv2のWebサーバーのソースコードを取得して、起動する

```bash
# PoC ディレクトリに移動
cd /Users/yusukemm/Developer/SysML/SysMLv2-poc

# ソースコードをダウンロード（git clone）
git clone https://github.com/Systems-Modeling/SysML-v2-API-Services.git

# ディレクトリに移動
cd SysML-v2-API-Services

# 安定版のタグに切り替え
git checkout 2025-02

# ビルドキャッシュを削除（初回は不要だが念のため）
sbt clean

# サーバーを起動（初回は数分〜十数分かかる）
sbt run
```

**起動成功のサイン**:
```
[info] p.c.s.AkkaHttpServer - Listening for HTTP on /0:0:0:0:0:0:0:0:9000
(Server started, use Enter to stop and go back to the console...)
```

**確認方法**:
ブラウザで `http://localhost:9000/docs/` を開く → Swagger UIが表示されれば成功

> **注意**: `sbt run` を実行したターミナルはサーバーが動き続ける。
> 別のターミナルを開いてAPIを叩く。
> サーバーを止めるには `sbt run` のターミナルで `Enter` キーを押す。

---

### Step 3: REST API の動作確認

**何をするか**: 実際にAPIを叩いて、モデルリポジトリが動いていることを確認する

> 以下のコマンドは **別のターミナル** で実行する（sbt runが動いているターミナルではなく）

#### 3-1. プロジェクト一覧を取得する（GET）

```bash
curl -s http://localhost:9000/projects | python3 -m json.tool
```

- `-s`: 進捗表示を消す（silent）
- `| python3 -m json.tool`: JSONを見やすく整形する
- 初回は空の配列 `[]` が返る（まだ何も作っていないので）

#### 3-2. プロジェクトを作成する（POST）

```bash
curl -s -X POST http://localhost:9000/projects \
  -H "Content-Type: application/json" \
  -d '{"@type": "Project", "name": "PoC Test Project"}' \
  | python3 -m json.tool
```

| 部分 | 意味 |
|---|---|
| `-X POST` | HTTPメソッドをPOST（作成）にする |
| `-H "Content-Type: application/json"` | 送信データの形式がJSONであることを伝えるヘッダー |
| `-d '{...}'` | 送信するJSONデータ本体 |

**期待されるレスポンス**（例）:
```json
{
  "@id": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
  "@type": "Project",
  "name": "PoC Test Project",
  ...
}
```

`@id` の値（UUID）がこのプロジェクトの識別子。以降の操作で使う。

#### 3-3. 作成したプロジェクトを個別取得する（GET）

```bash
# ↓ <PROJECT_ID> を 3-2 で返ってきた @id の値に置き換える
curl -s http://localhost:9000/projects/<PROJECT_ID> | python3 -m json.tool
```

#### 3-4. もう一度プロジェクト一覧を取得する

```bash
curl -s http://localhost:9000/projects | python3 -m json.tool
```

今度は作成したプロジェクトが配列に含まれているはず。

---

### Step 4: Python スクリプトで一括テスト（任意）

手動でcurlを叩く代わりに、用意済みのPythonスクリプトで一括テストもできる。

```bash
# requests ライブラリをインストール（未インストールの場合）
pip3 install requests

# テストスクリプトを実行
cd /Users/yusukemm/Developer/SysML/SysMLv2-poc
python3 scripts/api_test.py
```

---

## 成果物（このPhaseで作成・利用するファイル）

| ファイル | 何のためのファイルか | 使い方 |
|---|---|---|
| `scripts/setup.sh` | 環境セットアップ自動化スクリプト | `./scripts/setup.sh` で PostgreSQL起動〜リポジトリクローンまでを一括実行 |
| `scripts/api_test.py` | REST API テスト用 Python スクリプト | `python3 scripts/api_test.py` でProject作成〜Element取得までを一括テスト |
| `SysML-v2-API-Services/` | API Services のソースコード（git clone） | `cd SysML-v2-API-Services && sbt run` でサーバー起動 |

---

## 確認チェックリスト

Phase 1 が完了したかどうか、以下で確認する。

| # | 確認項目 | どうなればOKか | 状態 |
|---|---|---|---|
| 1.1 | PostgreSQL が起動している | `docker ps` で `sysml2-postgres` が `Up` | ⬜ |
| 1.2 | API Services が起動している | `http://localhost:9000/docs/` がブラウザで表示される | ⬜ |
| 1.3 | Swagger UI が表示される | ブラウザにAPIの一覧が表示される | ⬜ |
| 1.4 | Project を作成できた | `POST /projects` で `201` レスポンスが返る | ⬜ |
| 1.5 | Project 一覧を取得できた | `GET /projects` で作成済みProjectが含まれる | ⬜ |
| 1.6 | Project を個別取得できた | `GET /projects/{id}` で正しいProjectが返る | ⬜ |

---

## うまくいかないときは

### PostgreSQL が起動しない
```bash
# コンテナの状態確認
docker ps -a

# ログ確認
docker logs sysml2-postgres

# コンテナを作り直す
docker stop sysml2-postgres
docker rm sysml2-postgres
# → Step 1 の docker run をもう一度実行
```

### sbt run が失敗する
```bash
# Java バージョン確認（11が必要）
java -version

# JAVA_HOME が正しいか確認
echo $JAVA_HOME

# キャッシュ削除して再ビルド
cd SysML-v2-API-Services
sbt clean
sbt run
```

### curl でエラーが返る
```bash
# サーバーが起動しているか確認
curl http://localhost:9000/projects
# → "Connection refused" ならサーバーが起動していない

# JSON の形式が正しいか確認（シングルクォートに注意）
# macOS のターミナルでは以下の形式で動く
curl -X POST http://localhost:9000/projects \
  -H "Content-Type: application/json" \
  -d '{"@type": "Project", "name": "Test"}'
```

---

## 次のステップ

Phase 1 が完了したら:
- → この Phase の結果をもとに、Commit / Element / Branch / Tag の操作に進む（Phase 1 の発展）
- → [Phase 2](./phase2.md) に進んで Jupyter 環境を構築する
