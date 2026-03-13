"""
SysMLv2 REST API テストスクリプト
PoC Phase 1: 基本的なAPI操作の確認
"""
import json
import sys
import requests

BASE_URL = "http://localhost:9000"


def print_response(label: str, resp: requests.Response):
    """レスポンスの整形表示"""
    print(f"\n{'='*60}")
    print(f"  {label}")
    print(f"  {resp.request.method} {resp.url}")
    print(f"  Status: {resp.status_code}")
    print(f"{'='*60}")
    try:
        print(json.dumps(resp.json(), indent=2, ensure_ascii=False))
    except Exception:
        print(resp.text[:500])


def test_1_list_projects():
    """1.5: プロジェクト一覧取得"""
    resp = requests.get(f"{BASE_URL}/projects")
    print_response("GET /projects - プロジェクト一覧", resp)
    assert resp.status_code == 200, f"Expected 200, got {resp.status_code}"
    return resp.json()


def test_2_create_project():
    """1.4: プロジェクト作成"""
    payload = {
        "@type": "Project",
        "name": "PoC Test Project"
    }
    resp = requests.post(
        f"{BASE_URL}/projects",
        json=payload,
        headers={"Content-Type": "application/json"}
    )
    print_response("POST /projects - プロジェクト作成", resp)
    assert resp.status_code == 201, f"Expected 201, got {resp.status_code}"
    project = resp.json()
    return project


def test_3_get_project(project_id: str):
    """1.6: プロジェクト個別取得"""
    resp = requests.get(f"{BASE_URL}/projects/{project_id}")
    print_response(f"GET /projects/{project_id} - プロジェクト個別取得", resp)
    assert resp.status_code == 200, f"Expected 200, got {resp.status_code}"
    return resp.json()


def test_4_create_commit(project_id: str):
    """2.1: Commit作成（要素を含む）"""
    payload = {
        "@type": "Commit",
        "change": [
            {
                "@type": "DataVersion",
                "payload": {
                    "@type": "Package",
                    "@id": "pkg-001",
                    "name": "VehicleModel"
                }
            }
        ]
    }
    resp = requests.post(
        f"{BASE_URL}/projects/{project_id}/commits",
        json=payload,
        headers={"Content-Type": "application/json"}
    )
    print_response(f"POST /projects/{project_id}/commits - Commit作成", resp)
    return resp


def test_5_get_elements(project_id: str, commit_id: str):
    """2.2: Commit内の要素一覧取得"""
    resp = requests.get(
        f"{BASE_URL}/projects/{project_id}/commits/{commit_id}/elements"
    )
    print_response(
        f"GET /projects/{project_id}/commits/{commit_id}/elements - 要素一覧",
        resp
    )
    return resp


def main():
    print("=" * 60)
    print("  SysMLv2 REST API PoC テスト")
    print("=" * 60)

    # 接続確認
    try:
        requests.get(f"{BASE_URL}/projects", timeout=5)
    except requests.ConnectionError:
        print(f"\n❌ API Services に接続できません ({BASE_URL})")
        print("   先に API Services を起動してください:")
        print("   cd SysML-v2-API-Services && sbt run")
        sys.exit(1)

    # Phase 1: 基本動作
    print("\n--- Phase 1: プロジェクト基本操作 ---")
    test_1_list_projects()

    project = test_2_create_project()
    project_id = project.get("@id")

    if project_id:
        test_3_get_project(project_id)

        # Phase 2: Commit & Element
        print("\n--- Phase 2: Commit & Element 操作 ---")
        commit_resp = test_4_create_commit(project_id)
        if commit_resp.status_code in (200, 201):
            commit = commit_resp.json()
            commit_id = commit.get("@id")
            if commit_id:
                test_5_get_elements(project_id, commit_id)

    print("\n\n✅ テスト完了")


if __name__ == "__main__":
    main()
