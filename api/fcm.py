import os
import json
import time
from typing import List, Dict, Any, Optional

import requests


def _get_project_id_from_sa(sa: Dict[str, Any]) -> Optional[str]:
    return sa.get("project_id")


def _get_access_token(creds_path: str) -> Optional[str]:
    """Obtient un access token OAuth2 à partir du service account (FCM HTTP v1)."""
    try:
        from google.oauth2 import service_account
        from google.auth.transport.requests import Request
    except Exception:
        return None

    scopes = ["https://www.googleapis.com/auth/firebase.messaging"]
    credentials = service_account.Credentials.from_service_account_file(
        creds_path, scopes=scopes
    )
    credentials.refresh(Request())
    return credentials.token


def _stringify_data_values(data: Optional[Dict[str, Any]]) -> Dict[str, str]:
    """FCM exige des valeurs de data en chaînes de caractères."""
    if not data:
        return {}
    string_data: Dict[str, str] = {}
    for k, v in data.items():
        try:
            string_data[str(k)] = v if isinstance(v, str) else json.dumps(v) if isinstance(v, (dict, list)) else str(v)
        except Exception:
            string_data[str(k)] = str(v)
    return string_data


def send_push(tokens: List[str], title: str, body: str, data: Optional[Dict[str, Any]] = None) -> int:
    """Envoie des notifications via FCM HTTP v1 (une requête par token).

    Prérequis .env:
      - FIREBASE_CREDENTIALS=chemin/vers/service_account.json
      - (optionnel) FIREBASE_PROJECT_ID=mon-projet

    Retourne le nombre de notifications envoyées avec succès (approx.).
    """
    sa_path = os.getenv("FIREBASE_CREDENTIALS")
    if not sa_path or not os.path.exists(sa_path):
        return 0

    # Charger le service account pour récupérer project_id si non fourni
    try:
        with open(sa_path, "r", encoding="utf-8") as f:
            sa = json.load(f)
    except Exception:
        return 0

    project_id = os.getenv("FIREBASE_PROJECT_ID") or _get_project_id_from_sa(sa)
    if not project_id:
        return 0

    access_token = _get_access_token(sa_path)
    if not access_token:
        return 0

    url = f"https://fcm.googleapis.com/v1/projects/{project_id}/messages:send"
    session = requests.Session()
    session.headers.update({
        "Authorization": f"Bearer {access_token}",
        "Content-Type": "application/json; charset=UTF-8",
    })

    success = 0
    payload_data = _stringify_data_values(data)
    for token in tokens:
        message = {
            "message": {
                "token": token,
                "notification": {
                    "title": title,
                    "body": body,
                },
                "data": payload_data,
                "android": {"priority": "high"},
            }
        }

        retried = False
        while True:
            try:
                resp = session.post(url, json=message, timeout=10)
                status = resp.status_code
                if status in (200, 201):
                    success += 1
                    break
                # Token expiré: on rafraîchit et on retente une fois
                if status == 401 and not retried:
                    new_token = _get_access_token(sa_path)
                    if not new_token:
                        break
                    access_token = new_token
                    session.headers.update({"Authorization": f"Bearer {access_token}"})
                    retried = True
                    continue
                # Backoff simple sur 429/5xx
                if status in (429, 500, 502, 503, 504) and not retried:
                    time.sleep(0.5)
                    retried = True
                    continue
                break
            except Exception:
                # on ignore pour ne pas casser la transaction métier
                break

    return success


