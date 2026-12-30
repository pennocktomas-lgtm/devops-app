FROM	python:3.14-slim-trixie
WORKDIR	/project
COPY	requirements.txt /project
RUN	pip install -r requirements.txt
COPY	app.py /project
RUN	useradd --create-home DevAppTest
USER	DevAppTest
EXPOSE	8000
CMD	["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "1", "app:app"] 