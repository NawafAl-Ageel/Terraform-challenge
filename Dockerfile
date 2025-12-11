FROM python:alpine

ADD ./simple-webapp-mysql/requirements.txt /opt/webapp-mysql/

WORKDIR /opt/webapp-mysql

RUN pip install -r requirements.txt

ADD ./simple-webapp-mysql /opt/webapp-mysql

EXPOSE 8080

CMD python /opt/webapp-mysql/app.py

