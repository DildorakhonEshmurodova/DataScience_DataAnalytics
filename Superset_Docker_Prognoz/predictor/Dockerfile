# Prognoz servisi: Python + pandas + scikit-learn + PostgreSQL drayveri
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY forecast.py predict.py schema.sql ./
CMD ["python", "-u", "predict.py"]