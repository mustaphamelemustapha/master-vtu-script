import logging
import sys


def configure_logging() -> None:
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
        stream=sys.stdout,
        force=True,
    )
    # Ensure uvicorn and app loggers output to stdout immediately
    for name in ("uvicorn", "uvicorn.error", "uvicorn.access", "app", "app.access"):
        l = logging.getLogger(name)
        l.setLevel(logging.INFO)
        if not l.handlers:
            h = logging.StreamHandler(sys.stdout)
            h.setFormatter(
                logging.Formatter("%(asctime)s | %(levelname)s | %(name)s | %(message)s")
            )
            l.addHandler(h)
        l.propagate = True

