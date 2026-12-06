#!/usr/bin/env python3
import json
from pathlib import Path
from typing import Any, TypeAlias

OpencodeJSON: TypeAlias = dict[str, Any]
PermissionRule: TypeAlias = dict[str, str]
Permissions: TypeAlias = list[PermissionRule]

subagent_model = "opencode-go/deepseek-v4.1-flash"
small_model = "opencode-go/deepseek-v4.1-flash"

BASE_CONFIG: OpencodeJSON = {
    "$schema": "https://opencode.ai/config.json",
    "model": "opencode-go/deepseek-v4.1-flash",
    "update": "disable",
    "default_agent": "plan",
    "experimental": {
        "todo": True,
    },
}


def rules(action: str, resources: dict[str, str]) -> Permissions:
    return [
        {"action": action, "resource": resource, "effect": effect}
        for resource, effect in resources.items()
    ]


core_permissions: Permissions = [
    {"action": "*", "resource": "*", "effect": "ask"},
    *rules(
        "external_directory",
        {
            "*": "ask",
            "/tmp/*": "allow",
            "/nix/*": "allow",
        },
    ),
    {"action": "webfetch", "resource": "*", "effect": "allow"},
    {"action": "subagent", "resource": "*", "effect": "allow"},
    {"action": "edit", "resource": "*", "effect": "allow"},
    {"action": "grep", "resource": "*", "effect": "allow"},
    {"action": "glob", "resource": "*", "effect": "allow"},
    {"action": "question", "resource": "*", "effect": "allow"},
    {"action": "websearch", "resource": "*", "effect": "allow"},
    *rules(
        "read",
        {
            "*": "allow",
            "*.env": "deny",
            "*.env.*": "deny",
            "*.env.example": "allow",
            "/nix/*": "allow",
            "/tmp/*": "allow",
        },
    ),
    *rules(
        "shell",
        {
            "*": "ask",
            "true": "allow",
            "nix run ./nixos#ci": "allow",
            "nix run ./nixos#ci 2>&1": "allow",
            "nix run ./nixos#ci 2>&1 | tail -30": "allow",
            "nix run ./nixos#nixos-ci": "allow",
            "nix run ./nixos#nvim-ci": "allow",
            "nix run ./nixos#workflows-ci": "allow",
            "nix run ./nixos#nixos-fmt": "allow",
            "nix run ./nixos#nixos-lint": "allow",
            "nix run ./nixos#nvim-fmt": "allow",
            "nix run ./nixos#nvim-lint": "allow",
            "nix run ./nixos#workflows-fmt": "allow",
            "nix run ./nixos#workflows-lint": "allow",
            "sqlfluff fix *": "allow",
            "sqlfluff lint *": "allow",
            ".venv/bin/sqlfluff lint supabase/migrations/*.sql supabase/seed.sql": "allow",
            ".venv/bin/sqlfluff fix supabase/migrations/*.sql supabase/seed.sql": "allow",
            "npx supabase db reset": "allow",
            "npx supabase status": "allow",
            "node scripts/seed-tests-accounts.js": "allow",
            "nix eval *": "allow",
            "nix search *": "allow",
            "rg": "allow",
            "rg *": "allow",
            "git status": "allow",
            "git status *": "allow",
            "cd *": "allow",
            "git diff": "allow",
            "git diff *": "allow",
            "pwd": "allow",
            "ls": "allow",
            "ls *": "allow",
            "curl *": "allow",
            "wget *": "allow",
            "grep": "allow",
            "grep *": "allow",
            "mmdc": "allow",
            "mmdc *": "allow",
            "*git push*": "deny",
            "*git commit*": "allow",
        },
    ),
]

plan_permissions: Permissions = [
    *core_permissions,
    {"action": "edit", "resource": "*", "effect": "deny"},
    {"action": "edit", "resource": "~/.opencode/plan/*", "effect": "allow"},
    {"action": "external_directory", "resource": "*", "effect": "allow"},
]

opencode_json: OpencodeJSON = {
    **BASE_CONFIG,
    "agents": {
        "general": {
            "model": subagent_model,
        },
        "explore": {
            "model": small_model,
        },
        "compaction": {
            "model": subagent_model,
        },
        "summary": {
            "model": small_model,
        },
        "title": {
            "model": small_model,
        },
        "build": {
            "permissions": core_permissions,
        },
        "plan": {
            "permissions": plan_permissions,
        },
    },
}

output = Path(__file__).resolve().parent / "opencode.json"
with open(output, "w", encoding="utf-8") as opened_file:
    json.dump(opencode_json, opened_file, indent=4)
    _ = opened_file.write("\n")
