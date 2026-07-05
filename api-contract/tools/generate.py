from __future__ import annotations

import argparse
import filecmp
import hashlib
import shutil
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request
from pathlib import Path


DATAMODEL_CODEGEN_VERSION = "0.67.0"
OPENAPI_GENERATOR_VERSION = "7.23.0"
WRAPPER_VERSION = "6"
GENERATOR_VERSION = (
    f"wrapper:{WRAPPER_VERSION};"
    f"datamodel-code-generator:{DATAMODEL_CODEGEN_VERSION};"
    f"openapi-generator:{OPENAPI_GENERATOR_VERSION}"
)


class GenerationError(Exception):
    pass


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate DTOs and clients from OpenAPI.")
    parser.add_argument("--check", action="store_true", help="Fail if generated files are stale.")
    parser.add_argument("--contract", type=Path, default=None, help="OpenAPI YAML path.")
    args = parser.parse_args()

    root = Path(__file__).resolve().parents[2]
    contract_path = args.contract or root / "api-contract" / "openapi.yaml"
    hash_path = root / "api-contract" / ".contract.hash"
    python_models_path = root / "server-app" / "app" / "generated" / "models.py"
    dart_client_dir = root / "mobile-app" / "packages" / "challenge_api"

    try:
        contract_bytes = contract_path.read_bytes()
        contract_hash = compute_hash(contract_bytes)

        if not args.check and is_generation_current(
            python_models_path,
            dart_client_dir,
            hash_path,
            contract_hash,
        ):
            print("OpenAPI contract unchanged; generated files are current.")
            return 0

        with tempfile.TemporaryDirectory(prefix="contract-generation-") as tmp:
            tmp_dir = Path(tmp)
            expected_python_models = tmp_dir / "models.py"
            expected_dart_client = tmp_dir / "challenge_api"

            generate_python_models(root, contract_path, expected_python_models)
            generate_dart_client(root, contract_path, expected_dart_client)

            if args.check:
                check_generated_outputs(
                    expected_python_models,
                    python_models_path,
                    expected_dart_client,
                    dart_client_dir,
                    hash_path,
                    contract_hash,
                )
                print("OpenAPI contract and generated files are current.")
                return 0

            replace_file(expected_python_models, python_models_path)
            replace_directory(expected_dart_client, dart_client_dir)
            hash_path.write_text(contract_hash + "\n", encoding="utf-8")
            print("OpenAPI generation complete.")
            return 0
    except (OSError, GenerationError) as exc:
        print(f"OpenAPI generation failed: {exc}", file=sys.stderr)
        return 1


def compute_hash(contract_bytes: bytes) -> str:
    hasher = hashlib.sha256()
    hasher.update(f"generator:{GENERATOR_VERSION}\n".encode("utf-8"))
    hasher.update(contract_bytes)
    return hasher.hexdigest()


def is_generation_current(
    python_models_path: Path,
    dart_client_dir: Path,
    hash_path: Path,
    contract_hash: str,
) -> bool:
    if not hash_path.exists() or hash_path.read_text(encoding="utf-8").strip() != contract_hash:
        return False
    return (
        python_models_path.exists()
        and (dart_client_dir / "lib" / "api.dart").exists()
        and (dart_client_dir / "pubspec.yaml").exists()
    )


def check_generated_outputs(
    expected_python_models: Path,
    python_models_path: Path,
    expected_dart_client: Path,
    dart_client_dir: Path,
    hash_path: Path,
    contract_hash: str,
) -> None:
    stale_paths: list[str] = []

    if not python_models_path.exists() or not filecmp.cmp(
        expected_python_models,
        python_models_path,
        shallow=False,
    ):
        stale_paths.append(str(python_models_path))

    if not dart_client_dir.exists() or not directories_match(expected_dart_client, dart_client_dir):
        stale_paths.append(str(dart_client_dir))

    if not hash_path.exists() or hash_path.read_text(encoding="utf-8").strip() != contract_hash:
        stale_paths.append(str(hash_path))

    if stale_paths:
        joined = "\n  - ".join(stale_paths)
        raise GenerationError(f"generated files are stale. Run `make generate`.\n  - {joined}")


def directories_match(expected: Path, actual: Path) -> bool:
    comparison = filecmp.dircmp(expected, actual, ignore=["pubspec.lock"])
    if comparison.left_only or comparison.right_only or comparison.funny_files:
        return False
    for filename in comparison.common_files:
        if not filecmp.cmp(expected / filename, actual / filename, shallow=False):
            return False
    return all(
        directories_match(expected / subdir, actual / subdir)
        for subdir in comparison.common_dirs
    )


def generate_python_models(root: Path, contract_path: Path, output_path: Path) -> None:
    datamodel_codegen = root / "server-app" / ".venv" / "bin" / "datamodel-codegen"
    if not datamodel_codegen.exists():
        raise GenerationError(
            "datamodel-codegen is not installed. "
            "Run `pip install -r server-app/requirements-dev.txt`."
        )

    run_command(
        [
            str(datamodel_codegen),
            "--input",
            str(contract_path),
            "--input-file-type",
            "openapi",
            "--openapi-scopes",
            "schemas",
            "--output",
            str(output_path),
            "--output-model-type",
            "pydantic_v2.BaseModel",
            "--target-python-version",
            "3.12",
            "--target-pydantic-version",
            "2.12",
            "--enum-field-as-literal",
            "all",
            "--extra-fields",
            "forbid",
            "--formatters",
            "builtin",
            "--disable-timestamp",
        ],
        cwd=root,
    )


def generate_dart_client(root: Path, contract_path: Path, output_dir: Path) -> None:
    openapi_generator_jar = ensure_openapi_generator(root)
    run_command(
        [
            "java",
            "-jar",
            str(openapi_generator_jar),
            "generate",
            "-g",
            "dart",
            "-i",
            str(contract_path),
            "-o",
            str(output_dir),
            "--additional-properties=pubName=challenge_api,pubLibrary=challenge_api,pubDescription=GeneratedChallengeApiClient,pubVersion=0.1.0,pubPublishTo=none,pubHomepage=,serializationLibrary=native_serialization",
            "--global-property",
            "apis,models,supportingFiles,apiDocs=false,modelDocs=false,apiTests=false,modelTests=false",
            "--minimal-update",
        ],
        cwd=root,
    )
    prune_dart_client_output(output_dir)


def prune_dart_client_output(output_dir: Path) -> None:
    for relative_path in (
        ".openapi-generator",
        ".openapi-generator-ignore",
        ".gitignore",
        ".travis.yml",
        "git_push.sh",
    ):
        path = output_dir / relative_path
        if path.is_dir():
            shutil.rmtree(path)
        elif path.exists():
            path.unlink()

    normalize_dart_pubspec(output_dir / "pubspec.yaml")


def normalize_dart_pubspec(path: Path) -> None:
    lines = path.read_text(encoding="utf-8").splitlines()
    kept_lines = [
        line
        for line in lines
        if line not in {"homepage: 'homepage'", "homepage: ''"}
    ]
    path.write_text("\n".join(kept_lines) + "\n", encoding="utf-8")


def ensure_openapi_generator(root: Path) -> Path:
    jar_path = (
        root
        / ".openapi-generator"
        / f"openapi-generator-cli-{OPENAPI_GENERATOR_VERSION}.jar"
    )
    if jar_path.exists():
        return jar_path

    jar_path.parent.mkdir(parents=True, exist_ok=True)
    url = (
        "https://repo1.maven.org/maven2/org/openapitools/openapi-generator-cli/"
        f"{OPENAPI_GENERATOR_VERSION}/openapi-generator-cli-{OPENAPI_GENERATOR_VERSION}.jar"
    )
    try:
        print(f"Downloading OpenAPI Generator CLI {OPENAPI_GENERATOR_VERSION}...")
        with urllib.request.urlopen(url, timeout=30) as response:
            jar_path.write_bytes(response.read())
    except (urllib.error.URLError, TimeoutError) as exc:
        raise GenerationError(f"failed to download OpenAPI Generator CLI from {url}: {exc}") from exc

    return jar_path


def run_command(command: list[str], cwd: Path) -> None:
    result = subprocess.run(
        command,
        cwd=cwd,
        check=False,
        capture_output=True,
        text=True,
    )
    if result.returncode != 0:
        raise GenerationError(
            "command failed:\n"
            f"  {' '.join(command)}\n"
            f"stdout:\n{result.stdout}\n"
            f"stderr:\n{result.stderr}"
        )


def replace_file(source: Path, destination: Path) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)
    if destination.exists() and filecmp.cmp(source, destination, shallow=False):
        print(f"unchanged {destination}")
        return
    shutil.copyfile(source, destination)
    print(f"wrote {destination}")


def replace_directory(source: Path, destination: Path) -> None:
    if destination.exists() and directories_match(source, destination):
        print(f"unchanged {destination}")
        return
    if destination.exists():
        shutil.rmtree(destination)
    shutil.copytree(source, destination)
    print(f"wrote {destination}")


if __name__ == "__main__":
    raise SystemExit(main())
