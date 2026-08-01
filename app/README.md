# Application

This is the hardened Flask app from
[devsecops-container-security-suite](https://github.com/NoraAlajmi/devsecops-container-security-suite),
reused here to demonstrate the same container actually running on the secure
AWS infrastructure built in this project — not a disconnected placeholder.

Fixes already applied in that repo and carried over here:
- Current, patched Alpine base image (not an outdated Python image with known CVEs)
- Runs as a non-root user (`appuser`)
- No hardcoded secrets — `FLASK_SECRET_KEY` is read from the environment
  and the app fails loudly (`KeyError`) if it's missing, rather than
  falling back to an insecure default

## Endpoints

- `GET /` — welcome message
- `GET /health` — `{"status": "ok"}`, used as the ALB target group health
  check

## Local development

```
cp .env.example .env   # fill in a real value, .env is gitignored
docker build -t secure-aws-webapp-app .
docker run --rm -p 5000:5000 --env-file .env secure-aws-webapp-app
curl http://localhost:5000/health
```

In this project, `FLASK_SECRET_KEY` is not supplied via `.env` in
production — it's injected by ECS from AWS Secrets Manager
(`infrastructure/terraform/secrets.tf`), never as a plaintext environment
file.
