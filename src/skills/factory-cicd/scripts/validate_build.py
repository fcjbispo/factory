#!/usr/bin/env python3
"""Valida o build.yml contra o schema da skill factory-cicd.

Uso: validate_build.py <build.yml> [--hosts <global-hosts.yml>]
Exit 0 = válido; exit 1 = erros. Avisos não bloqueiam.
"""
from __future__ import annotations

import sys
from pathlib import Path

import yaml

GLOBAL_HOSTS = Path.home() / ".config/factory/build-hosts.yml"

DOCKER_REGISTRY_FIELDS = {"registry", "namespace", "auth"}
STATIC_HTTP_FIELDS = {"transport", "ssh_alias", "base"}


def load_yaml(path: Path) -> dict:
    with open(path, encoding="utf-8") as fh:
        return yaml.safe_load(fh) or {}


def main() -> int:
    if len(sys.argv) < 2:
        print("uso: validate_build.py <build.yml> [--hosts <global-hosts.yml>]")
        return 1
    build_path = Path(sys.argv[1])
    hosts_path = Path(sys.argv[sys.argv.index("--hosts") + 1]) if "--hosts" in sys.argv else GLOBAL_HOSTS

    errors: list[str] = []
    warnings: list[str] = []

    if not build_path.exists():
        print(f"ERRO: {build_path} não existe")
        return 1
    cfg = load_yaml(build_path)

    global_hosts: dict = {}
    if hosts_path.exists():
        global_hosts = load_yaml(hosts_path).get("hosts", {}) or {}
    elif hosts_path == GLOBAL_HOSTS:
        warnings.append(f"config global de hosts ausente: {hosts_path}")

    hosts: dict = dict(global_hosts)
    hosts.update(cfg.get("hosts", {}) or {})

    # project
    project = cfg.get("project") or {}
    if not project.get("name"):
        errors.append("project.name é obrigatório")
    version = project.get("version") or {}
    if not version.get("value") and not version.get("from"):
        errors.append("project.version: informe 'value' ou 'from'")

    # ci
    ci_steps = (cfg.get("ci") or {}).get("steps") or []
    if not ci_steps:
        warnings.append("ci.steps vazio: 'make ci' não fará nada")

    # targets
    targets = cfg.get("targets") or {}
    if not targets:
        errors.append("targets: informe ao menos um alvo de build")
    for name, spec in targets.items():
        kind = (spec or {}).get("kind")
        if kind == "docker-image":
            if not spec.get("dockerfile"):
                errors.append(f"targets.{name}: dockerfile é obrigatório")
            if not spec.get("platforms"):
                errors.append(f"targets.{name}: platforms é obrigatório")
            if not spec.get("tags"):
                errors.append(f"targets.{name}: tags é obrigatório")
            pub = spec.get("publish") or {}
            if not pub.get("host"):
                errors.append(f"targets.{name}: publish.host é obrigatório")
            elif pub.get("host") not in hosts:
                errors.append(
                    f"targets.{name}: host '{pub.get('host')}' não existe (nem inline nem em {hosts_path})"
                )
            if not pub.get("repository"):
                errors.append(f"targets.{name}: publish.repository é obrigatório")
        elif kind == "artifact":
            if not spec.get("build"):
                errors.append(f"targets.{name}: build (comando) é obrigatório")
            if not spec.get("dist"):
                errors.append(f"targets.{name}: dist (pasta) é obrigatório")
            pub = spec.get("publish") or {}
            if not pub.get("host"):
                errors.append(f"targets.{name}: publish.host é obrigatório")
            elif pub.get("host") not in hosts:
                errors.append(
                    f"targets.{name}: host '{pub.get('host')}' não existe (nem inline nem em {hosts_path})"
                )
            if not pub.get("path"):
                errors.append(f"targets.{name}: publish.path é obrigatório")
            elif "{platform}" in str(pub.get("path")) and not spec.get("platform"):
                errors.append(
                    f"targets.{name}: publish.path usa {{platform}} — defina o campo "
                    "'platform' (ex.: linux-amd64, windows-amd64, darwin-arm64); um target por plataforma"
                )
        else:
            errors.append(f"targets.{name}: kind '{kind}' inválido (docker-image | artifact)")

    # hosts declarados
    for alias, spec in (cfg.get("hosts") or {}).items():
        kind = (spec or {}).get("kind")
        if kind == "docker-registry":
            missing = DOCKER_REGISTRY_FIELDS - set(spec)
            if missing:
                errors.append(f"hosts.{alias}: campos faltando: {sorted(missing)}")
        elif kind == "static-http":
            missing = STATIC_HTTP_FIELDS - set(spec)
            if missing:
                errors.append(f"hosts.{alias}: campos faltando: {sorted(missing)}")
            elif spec.get("transport") != "ssh":
                errors.append(f"hosts.{alias}: transport suportado: ssh")
        elif kind:
            errors.append(f"hosts.{alias}: kind '{kind}' inválido (docker-registry | static-http)")

    for w in warnings:
        print(f"AVISO: {w}")
    if errors:
        for e in errors:
            print(f"ERRO: {e}")
        print(f"\n{build_path}: INVÁLIDO ({len(errors)} erro(s))")
        return 1
    print(f"{build_path}: OK ({len(targets)} target(s), {len(hosts)} host(s) resolvido(s))")
    return 0


if __name__ == "__main__":
    sys.exit(main())
