# mini-build-agent-lab

A small beginner-friendly project to practice **SRE/platform** ideas:
- Linux build-agent style container
- Bun package manager cache
- Turborepo build cache
- Kubernetes PVC mounts for cache persistence

---

## Why this lab exists

In real CI systems (like Azure DevOps), Linux build agents run builds repeatedly.
If cache is persisted between runs, builds are usually faster.

This lab simulates that pattern in a very small project.

---

## Project structure

```text
mini-build-agent-lab/
  README.md
  Dockerfile
  package.json
  bunfig.toml
  turbo.json

  apps/
    web/
      package.json
      src/
        index.js

  scripts/
    first-build.sh
    second-build.sh
    inspect-cache.sh

  k8s/
    deployment.yaml
    bun-cache-pvc.yaml
    turbo-cache-pvc.yaml
```

---

## What each file does

### Root files

- `package.json`
  - Defines a Bun workspace (`apps/*`).
  - Adds Turborepo as a dev dependency.
  - Exposes `build` script (`turbo run build`).

- `bunfig.toml`
  - Bun configuration file.
  - Kept minimal for learning.

- `turbo.json`
  - Defines Turborepo task pipeline.
  - `build` task outputs `dist/**`, which lets Turbo cache build outputs.

- `Dockerfile`
  - Linux container image with Bun preinstalled.
  - Installs common tools (bash/curl/git).
  - Defines cache paths:
    - `BUN_INSTALL_CACHE_DIR=/cache/bun`
    - `TURBO_CACHE_DIR=/cache/turbo`
  - Creates those directories so PVCs can mount there.

### App files

- `apps/web/package.json`
  - Very simple `build` command that copies `src/index.js` into `dist/`.
  - Writes build timestamp to `dist/build-info.txt`.

- `apps/web/src/index.js`
  - Tiny JavaScript file to simulate app source.

### Script files

- `scripts/first-build.sh`
  - Runs first install/build to warm caches.

- `scripts/second-build.sh`
  - Runs same install/build again to observe cache re-use.

- `scripts/inspect-cache.sh`
  - Shows cache folder sizes and a few directories.

### Kubernetes files

- `k8s/bun-cache-pvc.yaml`
  - PVC for Bun package cache.

- `k8s/turbo-cache-pvc.yaml`
  - PVC for Turborepo cache.

- `k8s/deployment.yaml`
  - One Deployment (`replicas: 1`) for a build-agent-like pod.
  - Mounts both PVCs at:
    - `/cache/bun`
    - `/cache/turbo`

---

## Beginner concept map

- **Container image (Dockerfile):** What software is available in the agent.
- **Pod (Deployment):** Running instance in Kubernetes.
- **PVC (PersistentVolumeClaim):** Storage that survives pod restarts.
- **Bun cache:** Stores downloaded package artifacts.
- **Turbo cache:** Stores task/build outputs.

Without PVCs, cache is lost when pod is recreated.
With PVCs, cache can persist and speed up later runs.

---

## Quick start (local)

> Prereq: Bun installed locally.

From `mini-build-agent-lab/`:

```bash
bun install
./scripts/first-build.sh
./scripts/second-build.sh
./scripts/inspect-cache.sh
```

You should see that the second run is usually quicker and reports cache hits.

---

## Quick start (Kubernetes idea)

1. Build and push image:

```bash
docker build -t <your-registry>/mini-build-agent-lab:latest .
docker push <your-registry>/mini-build-agent-lab:latest
```

2. Update image name in `k8s/deployment.yaml`.

3. Apply manifests:

```bash
kubectl apply -f k8s/bun-cache-pvc.yaml
kubectl apply -f k8s/turbo-cache-pvc.yaml
kubectl apply -f k8s/deployment.yaml
```

4. Exec into pod and run scripts:

```bash
kubectl get pods
kubectl exec -it <pod-name> -- bash
cd /workspace/mini-build-agent-lab
./scripts/first-build.sh
./scripts/second-build.sh
./scripts/inspect-cache.sh
```

---

## What to try next

- Change `apps/web/src/index.js`, run second build again, and observe partial cache misses.
- Scale deployment to 0 then back to 1 and check whether cache still exists.
- Add another app under `apps/` to see Turborepo behavior in multi-project builds.
