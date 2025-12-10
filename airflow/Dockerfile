FROM docker.io/apache/airflow:3.1.3-python3.12

USER airflow

COPY requirement.txt .

RUN pip install --upgrade pip

RUN pip install --no-cache-dir -r requirement.txt

