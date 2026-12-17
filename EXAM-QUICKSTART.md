# SSED ESE Mock: practical quick guide

Run this repository in **Ubuntu/WSL2 with Docker Desktop integration** (the exam manual uses Bash, `kubectl`, Terraform and Helm). Start from this directory. The configs are reference answers; use the actual VM IP, registry address, cluster image-loading method and ports assigned in the exam.

## Before the exam

Install Docker Desktop with WSL2 integration, Git, Node 20/22, `kubectl`, Minikube (or Kind), Helm 3, Terraform 1.9+, Multipass (if using a VM), `curl`, `jq` and Bash. In Ubuntu run `docker compose version`, `kubectl version --client`, `helm version`, and `terraform version` to confirm. Do not commit `.env`, passwords, private SSH keys, `.terraform/`, or Terraform state.

```bash
cp .env.example .env
# edit .env: use a strong local JWT_SECRET and a password you know
docker compose config
docker compose up -d --build
docker compose ps
curl -i http://localhost/health
curl -i http://localhost/api/
docker compose logs -f backend
```

If host port 80 is busy, run `HOST_HTTP_PORT=8080 docker compose up -d --build` and visit `http://localhost:8080`. Backend, PostgreSQL and Redis intentionally have no published host ports. Docker's service DNS (`backend`, `postgres`, `redis`) lets containers reach one another on `taskflow-net`. The frontend's Nginx serves the React build and reverse-proxies `/api/` and `/health`; forwarding headers preserve the original request details.

## Lab 1: Compose and Nginx

Files: `backend/Dockerfile`, `frontend/Dockerfile`, `docker-compose.yml`, `frontend/nginx.conf`. Frontend uses a multi-stage build: Node compiles Vite assets; small Nginx image serves them. Backend installs production dependencies and runs as non-root. `depends_on` waits for healthy database/cache before backend and healthy backend before frontend. The named user-defined bridge gives automatic DNS and isolates app traffic.

Useful checks: `docker compose ps`, `docker network inspect taskflow-net`, `docker compose exec backend wget -qO- http://backend:3000/health`, `docker compose exec frontend nginx -t`.

## Lab 2: registry and VM

```bash
docker run -d --restart unless-stopped -p 5000:5000 --name local-registry registry:2
docker compose build
docker compose push
curl http://localhost:5000/v2/_catalog
```

The Compose image tags already target `localhost:5000/ssed-frontend:1.0.0` and `localhost:5000/ssed-backend:1.0.0`. For a VM, install Docker there, configure it to trust/reach the host's registry address (inside a VM, `localhost` means the VM), then pull the two tagged images. Run PostgreSQL, Redis, backend and frontend on a private Docker network; publish only frontend port 80. Allow SSH and TCP/80 in UFW. Set `VM_PUBLIC_IP`, `VM_SSH_USER`, and an absolute `VM_SSH_KEY` in `verify.env`. Confirm `http://<VM-IP>` from the host. Do not expose backend/DB/cache ports.

## Lab 3: Terraform

`terraform/main.tf` demonstrates provider, Docker network, image, container, labels and an endpoint output. It is deliberately a small isolated demo, so it does not conflict with Compose.

```bash
terraform -chdir=terraform fmt -recursive
terraform -chdir=terraform init
terraform -chdir=terraform plan
terraform -chdir=terraform apply
terraform -chdir=terraform output
terraform -chdir=terraform state list
terraform -chdir=terraform plan -detailed-exitcode
# change a label, plan and apply once to show an update
terraform -chdir=terraform destroy
```

Declarative means you describe the desired resources; Terraform compares configuration with state/provider reality and computes changes. A provider translates Terraform resources into a platform API. State records resource identities and attributes so Terraform can map configuration to real objects. `init` installs providers, `plan` previews changes, `apply` makes them, `destroy` removes managed resources.

## Lab 4: Kubernetes

Start a cluster (`minikube start --driver=docker`) and build/load the images:

```bash
docker compose build
minikube image load localhost:5000/ssed-frontend:1.0.0
minikube image load localhost:5000/ssed-backend:1.0.0
kubectl apply -f k8s/taskflow.yaml
kubectl get pods,svc
kubectl get deployment ssed-frontend
kubectl delete pod -l app=ssed-frontend --wait=false
kubectl get pods -w
kubectl port-forward svc/ssed-frontend-svc 8081:80
```

Open `http://localhost:8081`. The deployment controller replaces a deleted pod to satisfy `replicas: 3`. A Service selector finds matching pods; `ClusterIP` is for in-cluster traffic, `NodePort` exposes the frontend. `apiVersion` selects the Kubernetes API group/version; `kind` is resource type; `metadata` names/labels it; `spec` describes desired state; `template` is the pod blueprint; `port` is the Service port and `targetPort` is the container port. The backend's DB/cache URLs use Kubernetes service DNS.

## Lab 5: Helm

```bash
helm lint --strict ./helm/ssed-makeup
helm install ssed-release ./helm/ssed-makeup --set image.tag=1.0.0
helm history ssed-release
# Build/publish/load the visible v2 image before upgrade
helm upgrade ssed-release ./helm/ssed-makeup --set image.tag=2.0.0
helm history ssed-release
helm rollback ssed-release 1
helm history ssed-release
helm uninstall ssed-release
```

Helm templates Kubernetes resources and values parameterize image tag, replicas and service port. A release stores rendered configuration and revision history. Install creates revision 1; upgrade creates revision 2; rollback to revision 1 creates a new revision (usually revision 3), it does not erase history; uninstall removes resources for the release.

## Lab 6: Prometheus and Grafana

With Compose app running, launch monitoring from repo root:

```bash
docker compose -f monitoring/docker-compose.monitoring.yml up -d
```

Prometheus UI: `http://localhost:9090` (Status → Targets; query `up`). Grafana: `http://localhost:3001`, `admin` / `admin`; the Prometheus data source and four-panel dashboard are provisioned. Grafana uses host port 3001 so the verifier can confirm that backend port 3000 is not published. The rules in `monitoring/alerts.yml` cover p95 latency and backend down. Prometheus scrapes/stores time-series and evaluates alert rules; Grafana queries that data to display dashboards. Metrics show what changed, alerts signal a threshold breach, dashboards help diagnose timing and scope. Generate requests against the app to see throughput/latency. `promtool check rules monitoring/alerts.yml` checks rule syntax if `promtool` is installed.

## Verification and written answers

From repo root, run the supplied checks one lab at a time after filling the matching values in `verify.env`:

```bash
bash verify.sh -c verify.env --suite lab1 -v
bash verify.sh -c verify.env --suite lab3 -v
bash verify.sh -c verify.env --suite lab4 -v
bash verify.sh -c verify.env --suite lab5 -v
bash verify.sh -c verify.env --suite lab6 -v
```

Lab 2 needs a reachable VM, its IP and SSH credentials. In this workspace the Multipass VM was created, but host TCP access to its current IP failed on ports 22 and 80, so TC2.3–TC2.5 are still pending. Do not put a guessed VM address or private key in `verify.env`. The latest all-lab run is in `evidence/final-report.json` and `evidence/final-junit.xml`; it passed 35 checks, failed none, and skipped only those 3 VM checks. Terraform is currently applied for the live idempotency check; run `terraform -chdir=terraform destroy` when finished. `--allow-destructive` permits the temporary Helm lifecycle and Kubernetes pod-recovery checks. Save screenshots of commands, browser/UI, and verification output as required by the exam. Commit configuration files, never generated secrets/state.
