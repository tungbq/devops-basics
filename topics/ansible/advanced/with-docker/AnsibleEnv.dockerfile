FROM python:3.13-alpine
RUN pip install --no-cache-dir ansible-core
CMD ["/bin/sh"]
