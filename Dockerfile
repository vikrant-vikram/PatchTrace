# PatchTrace PoV — hardened real-fire sandbox image.
# The engine ships as compiled bytecode only (no .py source in the image).
# Python is pinned to 3.13 to match the shipped .pyc magic.
FROM python:3.13-slim

# live-fire dependencies (installed at build time; runtime has no network)
RUN pip install --no-cache-dir jinja2 lxml PyYAML defusedxml \
    && rm -rf /root/.cache

WORKDIR /app
COPY app/ /app/
RUN mkdir -p /work && useradd -m -u 10001 ptuser && chown -R ptuser /app /work

# real-fire ON (safe only because run.sh runs this image with strict confinement);
# never write .pyc, never buffer stdout.
ENV PATCHTRACE_REALFIRE=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    TMPDIR=/tmp

USER ptuser
ENTRYPOINT ["python", "-I", "/app/patchtrace_run.pyc"]
CMD ["--scope"]
