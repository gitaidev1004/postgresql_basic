FROM python:3.11-slim
WORKDIR /worker
COPY requirements.txt /worker/
RUN pip install --no-cache-dir -r /worker/requirements.txt
COPY . /worker
CMD ["celery", "-A", "worker.celery_app.celery_app", "worker", "--loglevel=info"]
