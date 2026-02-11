# AI/ML Infrastructure — Build-Stage Output

> **Architecture Governance Factory** — ML model serving as Build-stage output (from example RFP).
> **Related article:** [AI/ML Infrastructure & LLMOps Patterns](https://sprinkle-stinger-24d.notion.site/AI-ML-Infrastructure-LLMOps-Patterns-de060819daf04b1eadd607a602d48686)

Reference implementations for AI/ML and LLMOps infrastructure. Generated/used by the governance flow Build stage.

## Patterns Implemented

### 1. Model Serving

- **KServe / ModelServer** - Deploy ML models as inference endpoints
- **S3 Model Storage** - Versioned model artifacts (see `infrastructure/`)
- **GPU Node Pools** - EKS node group for GPU workloads (`ml-workloads`)

### 2. MLOps Pipeline

- **Training Pipeline** - GitHub Actions workflow for model training
- **Model Registry** - S3 with versioning for model artifacts
- **A/B Testing** - Canary deployments via Kubernetes

### 3. LLMOps Considerations

- **Prompt/Context Storage** - ConfigMaps for prompt templates
- **Embedding Pipelines** - Vector store integration patterns
- **Cost & Latency** - Observability for LLM calls

## Directory Structure

```
ai-ml-infrastructure/
├── kubernetes/         # Model server deployments
├── pipelines/          # MLOps pipeline definitions
├── docker/             # Model server Dockerfile
└── README.md
```

## Usage

### Deploy Model Server

```bash
kubectl apply -f kubernetes/model-server.yaml
```

### Run Training Pipeline

The training pipeline runs on release or manual trigger. Configure:

- `S3_MODEL_BUCKET` - Where to upload trained models
- `MLFLOW_TRACKING_URI` - Optional MLflow for experiment tracking

### GPU Nodes

The infrastructure includes an optional GPU node group (`ml-workloads`). Scale when needed:

```bash
kubectl scale nodegroup ml-workloads --desired=1 -n kube-system
```
