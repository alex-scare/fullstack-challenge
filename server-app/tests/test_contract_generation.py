from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def test_mobile_client_generation_excludes_backend_admin_surface() -> None:
    mobile_api_dir = ROOT / "mobile-app" / "packages" / "challenge_api" / "lib"

    assert not (mobile_api_dir / "api" / "admin_api.dart").exists()
    assert not (mobile_api_dir / "model" / "ingestion_response.dart").exists()
    assert not (mobile_api_dir / "model" / "entity_ingestion_result.dart").exists()

    public_api = (mobile_api_dir / "api.dart").read_text(encoding="utf-8")

    assert "admin_api.dart" not in public_api
    assert "ingestion_response.dart" not in public_api
    assert "entity_ingestion_result.dart" not in public_api


def test_mobile_client_generation_excludes_readiness_surface() -> None:
    mobile_api_dir = ROOT / "mobile-app" / "packages" / "challenge_api" / "lib"

    assert not (mobile_api_dir / "api" / "readiness_api.dart").exists()
    assert not (mobile_api_dir / "model" / "readiness_response.dart").exists()

    public_api = (mobile_api_dir / "api.dart").read_text(encoding="utf-8")

    assert "readiness_api.dart" not in public_api
    assert "readiness_response.dart" not in public_api
