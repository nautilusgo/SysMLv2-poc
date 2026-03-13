#!/bin/bash
# SysMLv2 PoC 環境セットアップスクリプト
set -e

POC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
echo "=== SysMLv2 PoC Setup ==="
echo "PoC Directory: $POC_DIR"

# ----- Phase 1: PostgreSQL + API Services -----

echo ""
echo "--- Phase 1: モデルリポジトリのセットアップ ---"

# Step 1: PostgreSQL Docker コンテナ
echo "[Step 1] PostgreSQL Docker コンテナの起動..."
if docker ps -a --format '{{.Names}}' | grep -q '^sysml2-postgres$'; then
    echo "  コンテナ 'sysml2-postgres' は既に存在します。"
    if docker ps --format '{{.Names}}' | grep -q '^sysml2-postgres$'; then
        echo "  → 実行中です。"
    else
        echo "  → 停止中です。起動します..."
        docker start sysml2-postgres
    fi
else
    echo "  コンテナを新規作成します..."
    docker run --name sysml2-postgres \
        -p 5432:5432 \
        -e POSTGRES_PASSWORD=mysecretpassword \
        -e POSTGRES_DB=sysml2 \
        -d postgres
fi
echo "  ✅ PostgreSQL 起動完了 (localhost:5432)"

# Step 2: SysML v2 API Services
echo ""
echo "[Step 2] SysML v2 API Services のクローン..."
if [ -d "$POC_DIR/SysML-v2-API-Services" ]; then
    echo "  既にクローン済みです。"
else
    cd "$POC_DIR"
    git clone https://github.com/Systems-Modeling/SysML-v2-API-Services.git
    cd SysML-v2-API-Services
    git checkout 2025-02
fi
echo "  ✅ API Services クローン完了"
echo ""
echo "  API Services を起動するには以下を実行:"
echo "    cd $POC_DIR/SysML-v2-API-Services && sbt run"
echo "  起動後: http://localhost:9000/docs/"

# ----- Phase 2: Jupyter 環境 (任意) -----

echo ""
echo "--- Phase 2: Jupyter 環境のセットアップ (任意) ---"

# Step 4: SysML v2 Release
echo "[Step 4] SysML v2 Release のクローン..."
if [ -d "$POC_DIR/SysML-v2-Release" ]; then
    echo "  既にクローン済みです。"
else
    cd "$POC_DIR"
    git clone https://github.com/Systems-Modeling/SysML-v2-Release.git
fi

# Step 5: API Cookbook
echo "[Step 5] SysML v2 API Cookbook のクローン..."
if [ -d "$POC_DIR/SysML-v2-API-Cookbook" ]; then
    echo "  既にクローン済みです。"
else
    cd "$POC_DIR"
    git clone https://github.com/Systems-Modeling/SysML-v2-API-Cookbook.git
fi

echo ""
echo "  Jupyter Kernel をインストールするには:"
echo "    cd $POC_DIR/SysML-v2-Release/install/jupyter"
echo "    chmod +x ./install.sh && ./install.sh"
echo ""
echo "=== セットアップ完了 ==="
echo ""
echo "次のステップ:"
echo "  1. API Services 起動:  cd $POC_DIR/SysML-v2-API-Services && sbt run"
echo "  2. API 動作確認:       curl http://localhost:9000/projects"
echo "  3. Jupyter 起動:       cd $POC_DIR && jupyter lab"
