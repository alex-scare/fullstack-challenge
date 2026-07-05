import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
GENERATOR = ROOT / "api-contract" / "tools" / "generate.py"


def run_generator(*args: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        [sys.executable, str(GENERATOR), *args],
        cwd=ROOT,
        check=False,
        capture_output=True,
        text=True,
    )


def test_generated_contract_outputs_are_current() -> None:
    result = run_generator("--check")

    assert result.returncode == 0, result.stderr
    assert "generated files are current" in result.stdout


def test_contract_generation_fails_clearly_for_invalid_openapi(tmp_path) -> None:
    invalid_contract = tmp_path / "openapi.yaml"
    invalid_contract.write_text(
        """
not: valid: yaml
""".lstrip(),
        encoding="utf-8",
    )

    result = run_generator("--contract", str(invalid_contract), "--check")

    assert result.returncode == 1
    assert "OpenAPI generation failed:" in result.stderr
    assert "command failed:" in result.stderr
