FROM python:3.12-alpine
LABEL org.opencontainers.image.description="NextWork learning project - Flask backend"
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
RUN adduser -D app
USER app
EXPOSE 8080
CMD ["python3", "app.py"]
