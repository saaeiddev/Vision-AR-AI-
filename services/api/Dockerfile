FROM python:3.12-slim
WORKDIR /app
COPY server.py ./server.py
COPY providers.py ./providers.py
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    VISIONAR_HOST=0.0.0.0 \
    VISIONAR_PORT=8787
EXPOSE 8787
CMD ["python", "server.py"]
