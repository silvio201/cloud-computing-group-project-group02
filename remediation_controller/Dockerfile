FROM python:3.13-slim

# show log output immediately in "docker logs"
ENV PYTHONUNBUFFERED=1

WORKDIR /app
RUN pip install --no-cache-dir fastapi uvicorn docker prometheus_client
COPY main.py .

EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
