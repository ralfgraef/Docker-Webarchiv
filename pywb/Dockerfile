FROM python:3.12-slim

RUN pip install --no-cache-dir pywb

WORKDIR /app/data

COPY pywb/entrypoint.sh /entrypoint.sh
COPY pywb/templates /opt/pywb-templates
RUN chmod +x /entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]
