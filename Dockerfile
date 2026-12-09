FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 \
    HOST=0.0.0.0

RUN useradd -r -s /usr/sbin/nologin svc-health && mkdir -p /opt/health-app

COPY app/server.py /opt/health-app/server.py

RUN chown  -R root:svc-health /opt/health-app \
    && chmod 750 /opt/health-app && chmod 640 /opt/health-app/server.py

USER svc-health

EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s --retries=3 \
    CMD python3 -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health')" || exit 1

CMD ["python3", "/opt/health-app/server.py"]
