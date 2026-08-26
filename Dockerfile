# Multi-stage Dockerfile for Task Tracker Flask App

# -------------------------
# Stage 1: Build
# -------------------------
FROM python:3.11-slim AS builder

WORKDIR /build

COPY requirements.txt .

RUN pip install --user --no-cache-dir -r requirements.txt


# -------------------------
# Stage 2: Runtime
# -------------------------
FROM python:3.11-slim

WORKDIR /app

# Create a non-root application user
RUN useradd -m -u 1000 appuser

# Copy installed Python packages
COPY --from=builder /root/.local /home/appuser/.local

# Copy application files
COPY app.py .
COPY templates/ templates/
COPY static/ static/
COPY tasks.json .

# Give the non-root user ownership of the application directory
RUN chown -R appuser:appuser /app /home/appuser/.local

# Runtime environment
ENV PATH=/home/appuser/.local/bin:$PATH \
    PYTHONUNBUFFERED=1 \
    FLASK_APP=app.py \
    FLASK_ENV=production

# Run with reduced privileges
USER appuser

EXPOSE 5000

# Container health check using Python standard library
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health')" || exit 1

CMD ["python", "app.py"]