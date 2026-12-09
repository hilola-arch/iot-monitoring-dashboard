FROM python:3.12-slim AS test

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py mqtt_handler.py test_app.py ./

RUN PYTHONPYCACHEPREFIX=/tmp/pycache python -m py_compile app.py mqtt_handler.py test_app.py \
    && python -m pytest -v -p no:cacheprovider \
    && python -c "from app import create_app; c = create_app(start_mqtt=False).test_client(); assert c.get('/').status_code == 200; assert c.get('/api/sensors').status_code == 200"

FROM python:3.12-slim AS runtime

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py mqtt_handler.py ./

ENV MQTT_BROKER=192.168.232.253
ENV MQTT_PORT=1883
ENV FLASK_HOST=0.0.0.0
ENV FLASK_PORT=5000

EXPOSE 5000

CMD ["python", "app.py"]
