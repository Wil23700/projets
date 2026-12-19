from pathlib import Path
import logging
import requests

LOG_PATH = Path(__file__).resolve().parent.parent / "logs" / "fetcher.log"
LOG_PATH.parent.mkdir(parents=True, exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    handlers=[
        logging.FileHandler(LOG_PATH, encoding="utf-8"),
        logging.StreamHandler(),
    ],
)


def fetch_json(url: str, timeout: float = 10.0) -> dict | list | None:
    try:
        response = requests.get(url, timeout=timeout)
        response.raise_for_status()
        return response.json()
    except requests.Timeout:
        logging.error("Timeout (%ss) sur %s", timeout, url)
    except requests.HTTPError as exc:
        status = exc.response.status_code if exc.response is not None else "?"
        logging.error("Erreur HTTP %s sur %s", status, url)
    except requests.RequestException as exc:
        logging.error("Erreur réseau sur %s : %s", url, exc)
    except ValueError:
        logging.error("Réponse non-JSON sur %s", url)
    return None
