FROM apache/spark:3.5.0

USER root

ENV PYTHONUNBUFFERED=1

RUN pip install --no-cache-dir \
    pandas==2.0.3 \
    psycopg[binary]==3.2.3 \
    python-dotenv==1.0.1

WORKDIR /app
