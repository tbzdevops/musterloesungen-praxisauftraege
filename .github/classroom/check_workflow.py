#!/usr/bin/env python3
import os
import re
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    yaml = None


def find_root():
    p = Path(__file__).resolve().parent
    while p != p.parent:
        if (p / ".github").is_dir():
            return p
        p = p.parent
    return Path(__file__).resolve().parent


ROOT = find_root()
RESULTS_FILE = os.environ.get("CLASSROOM_RESULTS")

PASS = 0
FAIL = 0


def record(status, description):
    if RESULTS_FILE:
        with open(RESULTS_FILE, "a", encoding="utf-8") as result_file:
            result_file.write(f"{status}\t{description}\n")


def check(description, condition, solution):
    global PASS, FAIL

    if condition:
        print(f"PASS: {description}")
        print(f"::notice title=PASS: {description}::Check erfolgreich bestanden")
        record("PASS", description)
        PASS += 1
    else:
        print(f"FAIL: {description}")
        print(f"::error title=FAIL: {description}::{solution}")
        record("FAIL", description)
        FAIL += 1


def read_text(path):
    if not path.exists():
        return ""
    return path.read_text(encoding="utf-8")


def check_terraform_backend():
    """Prüft Step 1: Terraform S3 Backend Konfiguration in backend.conf"""
    backend_conf_path = ROOT / "terraform" / "backend.conf"
    conf_text = read_text(backend_conf_path)

    bucket_match = re.search(r'bucket\s*=\s*["\']?([^"\'\s]+)["\']?', conf_text)
    bucket_valid = bool(
        bucket_match
        and "<" not in bucket_match.group(1)
        and "DEIN" not in bucket_match.group(1)
        and len(bucket_match.group(1)) > 3
    )
    check(
        "Step 1: S3 Bucket in terraform/backend.conf konfiguriert",
        bucket_valid,
        "Trage deinen tatsächlichen S3-Bucket-Namen in terraform/backend.conf ein (z. B. bucket = 'techstyle-tfstate').",
    )


def check_terraform_vars():
    """Prüft Step 4: Master und Worker Node Counts in terraform.tfvars"""
    tfvars_path = ROOT / "terraform" / "terraform.tfvars"
    content = read_text(tfvars_path)

    worker_match = re.search(r'join_worker_count\s*=\s*([0-9]+)', content)
    worker_count = int(worker_match.group(1)) if worker_match else 0
    check(
        "Step 4: join_worker_count in terraform.tfvars ist mindestens 2",
        worker_count >= 2,
        "Setze join_worker_count = 2 (oder höher) in terraform/terraform.tfvars.",
    )

    master_match = re.search(r'master_count\s*=\s*([0-9]+)', content)
    master_count = int(master_match.group(1)) if master_match else 0
    check(
        "Step 4: master_count in terraform.tfvars ist mindestens 3",
        master_count >= 3,
        "Setze master_count = 3 (oder höher) in terraform/terraform.tfvars.",
    )


def check_ansible_roles():
    """Prüft Step 5: Ansible Roles für Container Runtime und Master"""
    all_nodes_path = ROOT / "ansible" / "kubernetes_all_nodes" / "tasks" / "main.yml"
    all_nodes_text = read_text(all_nodes_path)

    has_containerd_cgroup = bool(
        re.search(r'^\s*-\s*name:.*SystemdCgroup', all_nodes_text, re.MULTILINE)
        or re.search(r'^\s*cmd:.*SystemdCgroup\s*=\s*true', all_nodes_text, re.MULTILINE)
    )
    check(
        "Step 5: kubernetes_all_nodes konfiguriert containerd mit SystemdCgroup=true",
        has_containerd_cgroup,
        "Entkommentiere bzw. konfiguriere in ansible/kubernetes_all_nodes/tasks/main.yml die Task mit SystemdCgroup = true.",
    )

    master_path = ROOT / "ansible" / "kubernetes_master" / "tasks" / "main.yml"
    master_text = read_text(master_path)

    has_kubeconfig = bool(
        re.search(r'^\s*-\s*name:.*\.kube', master_text, re.MULTILINE)
        or re.search(r'^\s*-\s*mkdir\s+-p\s+\$HOME/\.kube', master_text, re.MULTILINE)
    )
    check(
        "Step 5: kubernetes_master richtet Kubeconfig (.kube/config) ein",
        has_kubeconfig,
        "Entkommentiere bzw. erstelle in ansible/kubernetes_master/tasks/main.yml die Task zum Einrichten der Kubeconfig (.kube/config).",
    )


def check_k8s_manifest():
    """Prüft Step 7: Kubernetes Manifest in k8s/app-deployment.yaml"""
    k8s_file = ROOT / "k8s" / "app-deployment.yaml"
    text = read_text(k8s_file)

    has_deployment = bool(re.search(r'^\s*kind:\s*Deployment\b', text, re.MULTILINE))
    has_service = bool(re.search(r'^\s*kind:\s*Service\b', text, re.MULTILINE))

    check(
        "Step 7: Kubernetes Applikations-Manifest enthält unkommentiertes Deployment und Service",
        has_deployment and has_service,
        "Erstelle bzw. entkommentiere in k8s/app-deployment.yaml das Deployment und den Service für die App.",
    )


def main():
    if RESULTS_FILE:
        Path(RESULTS_FILE).write_text("", encoding="utf-8")

    check_terraform_backend()
    check_terraform_vars()
    check_ansible_roles()
    check_k8s_manifest()

    print("")
    print("-----------------------------------------")
    print("Zusammenfassung")
    print("-----------------------------------------")
    print(f"Erfüllt: {PASS} Kriterien")
    print(f"Offen:   {FAIL} Kriterien")
    print("-----------------------------------------")

    return 1 if FAIL else 0


if __name__ == "__main__":
    sys.exit(main())
