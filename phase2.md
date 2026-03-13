# Phase 2: Jupyter 環境の構築とインタラクティブなモデリング

## このPhaseでやること（ゴール）

Phase 1 で構築したモデルリポジトリ（API Services + PostgreSQL）に加えて、
**Jupyter上でSysMLv2のモデルを書いて実行し、リポジトリに保存できる環境**を作る。

さらに、公式が提供する **API Cookbook**（APIの使い方レシピ集）を実行して、
APIの利用パターンを理解する。

---

## 前提条件

- **Phase 1 が完了していること**（PostgreSQL + API Services が起動できる状態）
- 以下のソフトウェアが追加で必要:

| ソフトウェア | 用途 | インストール先 |
|---|---|---|
| Java 21+ | SysML Jupyter Kernel の実行に必要 | https://adoptium.net/temurin/releases/?version=21 |
| Miniconda / Anaconda | Jupyter 環境の管理 | https://docs.conda.io/en/latest/miniconda.html |

> **注意: Java バージョンの使い分け**
> - Phase 1 の API Services → **Java 11**
> - Phase 2 の Jupyter Kernel → **Java 21+**
> - 同時に使う場合は `JAVA_HOME` を切り替えるか、`jenv` 等のバージョン管理ツールを使う

---

## 用語解説（初学者向け）

### Jupyter 関連の用語

| 用語 | 意味 |
|---|---|
| **Jupyter** | Webブラウザ上でコードを書いて実行できるノート型のツール。「対話型メモ帳+実行環境」 |
| **JupyterLab** | Jupyterの新しいUI。複数のノートブックやターミナルをタブで管理できる |
| **Notebook（ノートブック）** | `.ipynb` ファイル。「セル」の集まりで、コードと説明文を混在させて書ける |
| **セル** | ノートブックの中の1ブロック。「コードセル」にコードを書いて実行ボタンを押すと結果が表示される |
| **Kernel（カーネル）** | ノートブック内のコードを実際に解釈・実行するエンジン。デフォルトはPython用。SysML Kernelを追加するとSysMLv2を実行できるようになる |
| **conda** | Pythonのパッケージ管理＋仮想環境管理ツール。Jupyter等のインストールに使う |

### SysML Kernel 関連の用語

| 用語 | 意味 |
|---|---|
| **SysML v2 Kernel** | Jupyter上でSysMLv2構文を実行するためのカーネル。パイロット実装の一部として提供される |
| **`%publish`** | SysML Kernelの特殊コマンド（マジックコマンド）。Jupyterで作成したモデルをAPI Servicesのリポジトリに保存する |
| **install.sh** | SysML Kernelのインストールスクリプト。`SysML-v2-Release/install/jupyter/` にある |

### API Cookbook 関連の用語

| 用語 | 意味 |
|---|---|
| **API Cookbook** | 「APIのレシピ集」。SysMLv2 REST APIの使い方をJupyter Notebookにまとめたもの |
| **レシピ（Recipe）** | Cookbookの中の1つのNotebook。特定の操作パターン（例: Projectを作る、要素を取得する）を順番に実演する |
| **requests** | PythonからHTTPリクエストを送るためのライブラリ。Cookbookの中でAPIを呼ぶのに使われている |

---

## 全体像（この Phase のアーキテクチャ）

```
あなたのPC
│
├─ ブラウザ (JupyterLab)
│  ├─ SysML Kernel のノートブック
│  │    → SysMLv2 構文を書いて実行
│  │    → %publish でリポジトリに保存
│  │
│  └─ Python Kernel のノートブック（Cookbook）
│       → Python + requests でAPIを呼ぶ
│       → APIの使い方パターンを学ぶ
│         │
│         ▼  HTTPリクエスト (localhost:9000)
│  ┌─────────────────────┐
│  │  API Services       │  ← Phase 1 で構築済み
│  │  localhost:9000      │
│  └─────────┬───────────┘
│  ┌─────────▼───────────┐
│  │  PostgreSQL         │  ← Phase 1 で構築済み
│  │  localhost:5432      │
│  └─────────────────────┘
```

---

## セットアップ手順

### Step 1: SysML v2 Release をクローンする

**何をするか**: SysML Kernelのインストーラを含むリリースパッケージを取得する

```bash
cd /Users/yusukemm/Developer/SysML/SysMLv2-poc
git clone https://github.com/Systems-Modeling/SysML-v2-Release.git
```

> このリポジトリには以下が含まれる:
> - `install/jupyter/` — Jupyter Kernel のインストーラ
> - `doc/` — SysMLv2 の仕様書（PDF）
> - `sysml/` — SysMLv2 のサンプルモデル
> - `sysml.library/` — SysMLv2 の標準ライブラリ

### Step 2: SysML Kernel をインストールする

**何をするか**: Jupyterに「SysMLv2を実行できるエンジン」を追加する

```bash
cd /Users/yusukemm/Developer/SysML/SysMLv2-poc/SysML-v2-Release/install/jupyter
chmod +x ./install.sh
./install.sh
```

**install.sh が行うこと**:
1. conda を使って Jupyter 関連パッケージをインストール
2. SysMLv2 の Kernel を Jupyter に登録
3. JupyterLab の拡張機能をインストール

**確認方法**:
```bash
# インストールされた Kernel の一覧を表示
jupyter kernelspec list

# → "sysml" が一覧に含まれていればOK
```

### Step 3: API Cookbook をクローンする

**何をするか**: APIの使い方レシピ集を取得する

```bash
cd /Users/yusukemm/Developer/SysML/SysMLv2-poc
git clone https://github.com/Systems-Modeling/SysML-v2-API-Cookbook.git
```

**Cookbook に含まれるノートブック一覧**:

| ファイル | 内容 |
|---|---|
| `Project_Commit_Branch_Tag_Recipe.ipynb` | プロジェクト・コミット・ブランチ・タグの操作パターン |
| `Element_Create_Update_Delete.ipynb` | 要素の作成・更新・削除 |
| `Element_Owned_Elements.ipynb` | 要素が持つ子要素の取得（再帰的にも可） |
| `Queries.ipynb` | モデルに対するクエリ（検索）の実行 |
| `Req_Str_Beh_Decomposition_Recipe.ipynb` | 要件・構造・振る舞いの分解ナビゲーション |
| `Req_Str_Beh_Decomposition_Recipe_Spacecraft_Example.ipynb` | 上記の宇宙機での実例 |

### Step 4: JupyterLab を起動する

**何をするか**: ブラウザ上の開発環境を起動する

```bash
cd /Users/yusukemm/Developer/SysML/SysMLv2-poc
jupyter lab
```

**起動成功のサイン**:
- ターミナルに `http://localhost:8888/lab?token=...` のようなURLが表示される
- ブラウザが自動で開く（開かない場合はURLをコピーしてブラウザに貼り付ける）

---

## やってみる: SysML Kernel でモデルを書く

### 4-1. SysML Kernel のノートブックを作成する

1. JupyterLab の Launcher（起動画面）で **「SysML v2」** をクリック
2. 新しいノートブックが開く

### 4-2. SysMLv2 の基本構文を書いて実行する

セル1に以下を入力して `Shift+Enter` で実行:
```sysml
part def Vehicle {
    doc /* 車両の定義 */
}
```

セル2:
```sysml
part def Engine {
    attribute horsePower : ScalarValues::Real;
}
```

セル3:
```sysml
part vehicle : Vehicle {
    part engine : Engine {
        attribute redefines horsePower = 150.0;
    }
}
```

各セルを実行するとパース（構文解析）されて、エラーがなければモデルが構築される。

### 4-3. モデルをリポジトリに保存する（%publish）

```sysml
%publish
```

> **前提**: Phase 1 の API Services が `localhost:9000` で起動していること。
> `%publish` を実行すると、Jupyterで作成したモデルが API Services を通じて
> PostgreSQL に保存される。

---

## やってみる: API Cookbook を実行する

### 5-1. Cookbook のノートブックを開く

1. JupyterLab の左サイドバーのファイルブラウザで `SysML-v2-API-Cookbook/` を開く
2. `Project_Commit_Branch_Tag_Recipe.ipynb` をダブルクリックで開く

### 5-2. API の接続先を確認する

Cookbook 内のノートブックは、デフォルトで外部のSSTサーバーに接続する設定になっている場合がある。
ローカル環境で使う場合は、接続先URLを `http://localhost:9000` に変更する。

```python
# ノートブック内のURLをローカルに変更
# 変更前（例）: base_url = "http://sysml2.intercax.com:9000"
# 変更後:
base_url = "http://localhost:9000"
```

### 5-3. セルを順番に実行する

ノートブックの各セルを上から順に `Shift+Enter` で実行していく。
各セルには以下のようなことが書かれている:

1. **説明（Markdownセル）** — 何をするかの解説
2. **コード（Pythonセル）** — APIを呼び出すPythonコード
3. **実行結果** — APIから返ってきたJSONデータ

---

## 成果物（このPhaseで作成・利用するファイル）

| ファイル/ディレクトリ | 何のためか | 使い方 |
|---|---|---|
| `SysML-v2-Release/` | リリースパッケージ（git clone） | `install/jupyter/install.sh` でKernelインストール |
| `SysML-v2-API-Cookbook/` | APIレシピ集（git clone） | JupyterLabで各 `.ipynb` を開いて実行 |
| `notebooks/` | 自作のノートブック置き場 | 自分で作ったノートブックをここに保存 |
| `models/vehicle.sysml` | サンプルSysMLv2モデル | SysMLv2の構文例。Jupyter上で試すネタ |

---

## 確認チェックリスト

| # | 確認項目 | どうなればOKか | 状態 |
|---|---|---|---|
| 2.1 | SysML Kernel がインストールされている | `jupyter kernelspec list` に `sysml` が表示される | ⬜ |
| 2.2 | JupyterLab が起動できる | ブラウザに JupyterLab の画面が表示される | ⬜ |
| 2.3 | SysML Kernel のノートブックを作成できる | Launcher で「SysML v2」を選択してノートブックが開く | ⬜ |
| 2.4 | SysML 構文が実行できる | `part def Vehicle;` をセルに書いて実行してエラーが出ない | ⬜ |
| 2.5 | `%publish` でリポジトリに保存できる | `%publish` 実行後、`GET /projects` でモデルが確認できる | ⬜ |
| 2.6 | Cookbook のノートブックが実行できる | `Project_Commit_Branch_Tag_Recipe.ipynb` が最後まで動く | ⬜ |

---

## うまくいかないときは

### install.sh が失敗する
```bash
# conda が認識されているか確認
conda --version

# Java 21+ が入っているか確認
java -version
# → "21.x.x" 以上が必要

# conda 環境を更新してからやり直し
conda update conda
cd SysML-v2-Release/install/jupyter
./install.sh
```

### JupyterLab で SysML Kernel が表示されない
```bash
# カーネル一覧を確認
jupyter kernelspec list

# 表示されない場合はインストールをやり直し
cd SysML-v2-Release/install/jupyter
./install.sh
```

### %publish が失敗する
- API Services が起動しているか確認: `curl http://localhost:9000/projects`
- API Services のURLが `localhost:9000` であることを確認
- Java バージョンの競合に注意（Kernel は Java 21+、API Services は Java 11）

### Cookbook のセルでエラーになる
```bash
# requests ライブラリがインストールされているか確認
pip install requests

# Cookbook 内の base_url がローカルを指しているか確認
# → "http://localhost:9000" に変更する
```

---

## 次のステップ

Phase 2 が完了したら:
- Cookbook の他のレシピ（Element CRUD、Queries 等）を順に試す
- 自分の設計対象でSysMLv2モデルを書いてみる
- PythonスクリプトからAPIを自動操作するツールを作ってみる
