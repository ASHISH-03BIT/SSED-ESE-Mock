# Exam screenshot checklist

Save screenshots in this folder using `Win + Shift + S` on Windows, then paste into Paint/Photos and save as PNG. Capture the full terminal window with the command and its successful output visible. For dashboards or app pages, include the browser URL and the relevant page. Do not include `.env`, passwords, SSH private keys, access tokens, or other secrets.

Suggested files:

1. `lab1-compose.png` — `docker compose ps`, all four services healthy, and browser `http://localhost`.
2. `lab1-network-proxy.png` — `docker network inspect taskflow-net`, `nginx -t`, and `/health` response.
3. `lab2-registry.png` — registry catalog with both `ssed-frontend` and `ssed-backend` version tags.
4. `lab2-vm.png` — Multipass VM IP, browser `http://<VM-IP>`, and the VM's `docker ps` output.
5. `lab2-firewall.png` — VM `ufw status` showing SSH/80 allowed and blocked restricted-port checks.
6. `lab3-terraform.png` — `terraform plan`, `terraform output`, `terraform state list`, and zero-drift plan.
7. `lab3-destroy.png` — `terraform destroy` completion and `terraform/destroy.log` evidence.
8. `lab4-kubernetes.png` — `kubectl get pods,svc`, 3/3 frontend replicas, and a browser page via port-forward.
9. `lab4-self-heal.png` — Pod deletion followed by a replacement Pod and restored 3/3 replicas.
10. `lab5-helm.png` — `helm history` showing install/upgrade/rollback revisions 1, 2, 3, and uninstall.
11. `lab6-prometheus.png` — Prometheus Targets page with scrape targets UP and Alerts page.
12. `lab6-grafana.png` — Grafana TaskFlow dashboard with its four panels.
13. `lab6-alert.png` — Prometheus alert state `firing` during the backend outage simulation.

The repository verifier logs are text records; exam instructions still ask for terminal/UI screenshots. Capture each live screen after the corresponding command finishes.

## Current completion status

- Latest full run: `final-report.json` and `final-junit.xml` (35 passed, 0 failed, 3 skipped).
- The three skips are Lab 2 VM reachability, firewall, and SSH audit. Multipass reports the VM running, but the host cannot connect to its current address on TCP 22 or 80. Capture the Lab 2 screenshots only after VM networking is reachable.
- No screenshots have been captured yet. The screenshots above are a checklist; use `Win + Shift + S` and save each PNG in this folder.
- Grafana is available at `http://localhost:3001` so host port 3000 remains closed for the backend isolation check.
