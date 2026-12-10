FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt
COPY server.py ./server.py
COPY public ./public
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    VISIONAR_MCP_HOST=0.0.0.0 \
    VISIONAR_MCP_PORT=8788
EXPOSE 8788
CMD ["python", "server.py"]
