# Praxis-Auftrag Tag 18: Infrastructure as Code (Terraform & Ansible Kubernetes Cluster)

## Übersicht

In diesem Praxisauftrag setzt ihr eine automatisierte Pipeline auf, die mittels **Terraform** die Basis-Infrastruktur (VPC, Subnets, Security Groups, EC2-Instanzen für Master und Worker Nodes) in AWS bereitstellt und anschliessend via **Ansible** und dem **AWS EC2 Dynamic Inventory** einen funktionsfähigen **Kubernetes-Cluster** mit Rollen (`kubernetes_all_nodes`, `kubernetes_master`, `kubernetes_network`, `helm_install`, `kubernetes_argoCD`, etc.) provisioniert.

Das Setup basiert auf der Integration von Terraform Remote State Management (AWS S3 & DynamoDB) und Idempotenz in CI/CD-Pipelines.

---

## Lernziele

- [x] **Terraform State Management** mit S3 Backend und S3 Native Locking (`use_lockfile`) konfigurieren
- [x] **Terraform Variablen** für Node-Zahlen (`join_worker_count`, `master_count`) steuern
- [x] **Ansible Dynamic Inventory** mit AWS EC2 Tags für Master- und Worker-Knoten aufsetzen
- [x] **Ansible Rollen & Idempotenz**: Modularisierte Rollen zur Cluster- und App-Konfiguration ausführen
- [x] **GitHub Actions Pipeline**: Terraform- und Ansible-Schritte orchestrieren
- [x] **Kubernetes Manifest**: Eine Beispiel-Applikation für das Cluster bereitstellen

---

## Ausgangslage & Struktur

Das Repository ist wie folgt aufgebaut:

```text
praxis-day18/
├── .github/
│   ├── classroom/
│   │   ├── check_workflow.py    # Autograding Checks für Classroom50
│   │   ├── grade.sh             # Test-Runner
│   │   └── report_score.py      # Score-Reporter
│   └── workflows/
│       ├── classroom.yml        # Classroom Autograding Workflow
│       └── terraform.yml        # CI/CD Pipeline für K8s Cluster Setup
├── terraform/
│   ├── main.tf                  # AWS Ressourcen (VPC, SG, EC2 für Master & Worker)
│   ├── variables.tf             # Variablen (Instanztypen, Counts, etc.)
│   ├── backend.tf               # S3 Backend Konfiguration
│   ├── backend.conf             # TODO: S3 Bucket eintragen (S3 Native Locking via use_lockfile)
│   └── terraform.tfvars         # TODO: Node Counts konfigurieren
├── ansible/
│   ├── 03amazon.aws_ec2.yml     # Dynamisches AWS Inventory
│   ├── cluster-setup.yml        # Master Playbook (führt die Rollen aus)
│   ├── kubernetes_all_nodes/    # TODO: Container-Runtime & System-Vorbereitung
│   ├── kubernetes_master/       # TODO: Master-Initialisierung & Kubeconfig
│   ├── kubernetes_network/      # CNI-Installation (Cilium / Flannel)
│   ├── kubernetes_genjoincommands/ # Join-Tokens generieren
│   ├── kubernetes_join_master/  # Multi-Master Join
│   ├── kubernetes_join_worker/  # Worker Node Join
│   ├── kubernetes_argoCD/       # ArgoCD Setup via Helm
│   ├── k9s/                     # k9s Terminal UI für Master Node
│   ├── kubernetes_monitoring/   # Prometheus & Grafana Stack via Helm
│   └── kubernetes_summary/      # Ausgabe der Passwörter & NodePorts
└── k8s/
    └── app-deployment.yaml      # TODO: Kubernetes Manifest für Applikation
```

---

## Aufgabenstellung (Schritt-für-Schritt)

### Step 1: S3 Bucket für Terraform State (Step 1 & 2)
1. Erstellt in eurer AWS-Learner-Lab-Umgebung einen S3-Bucket (z.B. `techstyle-tfstate-<euer-name>`).
2. Das Locking erfolgt nativ über S3 via `use_lockfile = true` in `backend.tf` (keine DynamoDB-Tabelle erforderlich).
3. Konfiguriert die Datei `terraform/backend.conf`:
   - Tragt euren Bucket-Namen ein.

### Step 2: SSH-Keypair für Ansible hinterlegen (Step 3)
Erstellt lokal ein SSH-Schlüsselpaar (oder nutzt euer bestehendes) und hinterlegt die Keys als GitHub Secrets:
- `SSH_PRIVATE_KEY` (Inhalt des Private Keys)
- `SSH_PUBLIC_KEY` (Inhalt des Public Keys `id_rsa.pub`)

### Step 3: AWS Credentials hinterlegen (Step 4)
Hinterlegt eure AWS Learner Lab Credentials als GitHub Repository Secrets:
- `AWS_REGION` (z. B. `us-east-1`)
- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `AWS_SESSION_TOKEN`

### Step 4: Cluster-Grösse konfigurieren (Step 5 & 6)
In `terraform/terraform.tfvars`:
- Setzt `join_worker_count = 2`
- Setzt `master_count = 3` (erhöht die Gesamtanzahl der Master Nodes auf mindestens 3; Terraform berechnet die beitretenden Nodes automatisch mit `master_count - 1`)

### Step 5: Ansible Rollen vervollständigen
In den Ansible-Rollen sind folgende **TODOs** umzusetzen:
- **`ansible/kubernetes_all_nodes/tasks/main.yml`**:
  - Container-Runtime `containerd` installieren und `SystemdCgroup = true` konfigurieren.
- **`ansible/kubernetes_master/tasks/main.yml`**:
  - Initialisierung der Control Plane via `kubeadm init`.
  - Kubeconfig für den Benutzer anlegen (`.kube/config` aus `/etc/kubernetes/admin.conf`).

### Step 6: GitHub Actions Workflow (`.github/workflows/terraform.yml`)
Führt die Pipeline aus:
- Initialisiert und wendet Terraform an (`terraform init -backend-config=backend.conf` && `terraform apply`).
- Startet das Ansible Playbook mit dem dynamischen Inventory:
  ```bash
  ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook ansible/cluster-setup.yml -i ansible/03amazon.aws_ec2.yml -u ubuntu --private-key ./id_rsa
  ```

### Step 7: Kubernetes Applikations-Manifest (`k8s/app-deployment.yaml`)
Erstellt ein Kubernetes Manifest mit Deployment und Service für eure Applikation:
- Deployment mit mind. 2 Replicas, Port 5001.
- Service (NodePort oder ClusterIP).

---

## ⚠️ Wichtig: Ressourcen aufräumen (Kostenfalle vermeiden!)

> [!CAUTION]
> Mehrere EC2-Instanzen, VPC-Ressourcen und EBS-Volumes in AWS verursachen laufende Kosten und können euer Learner-Lab-Budget schnell aufbrauchen!
> 
> Sobald ihr den Praxisauftrag abgeschlossen und bewertet habt (oder wenn ihr für den Tag fertig seid), **müsst ihr die Infrastruktur unbedingt zerstören**:
> 
> **Option A (automatisiert via GitHub Actions):**
> Kommentiert am Ende von `.github/workflows/terraform.yml` den vorbereiteten `Terraform Destroy`-Schritt ein, pusht die Änderung und lasst die Pipeline durchlaufen:
> ```yaml
> - name: Terraform Destroy
>   if: always()
>   working-directory: ./terraform
>   run: terraform destroy -auto-approve
> ```
> 
> **Option B (lokal via CLI):**
> ```bash
> cd terraform
> terraform init -backend-config=backend.conf
> terraform destroy -auto-approve
> ```

---

## Lokale Überprüfung & Autograding

Ihr könnt die Erfüllung der Kriterien jederzeit lokal überprüfen:

```bash
bash .github/classroom/grade.sh
```
