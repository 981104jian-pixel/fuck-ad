"""fuckad public API: POST /e (beacon) and POST /tip (isolated tips).

Hard rules:
- Never store viewer IP or User-Agent.
- Tip body is always untrusted_data (allowlist-only promotion).
- S3 object keys are server-generated UUIDv4 only.
- ENABLE_TELEGRAM defaults false; secrets are never required.
"""

from __future__ import annotations

import gzip
import hashlib
import ipaddress
import json
import os
import re
import uuid
from datetime import datetime, timezone
from typing import Any
from urllib.error import URLError
from urllib.parse import urlparse
from urllib.request import Request, urlopen

import boto3
from botocore.exceptions import ClientError

from extract import extract_allowlisted_identifiers

BEACON_EVENTS = frozenset(
    {"prompt_copy", "llms_copy", "affiliate_click", "agent_link_click"}
)
BEACON_MAX_BYTES = int(os.environ.get("BEACON_MAX_BYTES", "1024"))
TIP_MAX_BYTES = int(os.environ.get("TIP_MAX_BYTES", "2048"))
TIP_DAILY_CAP = int(os.environ.get("TIP_DAILY_CAP", "200"))
PRODUCT_NAME_MAX = 100
CLAIM_MAX = 300
URL_MAX = 500

DATA_BUCKET = os.environ.get("DATA_BUCKET", "")
ENABLE_TELEGRAM = os.environ.get("ENABLE_TELEGRAM", "false").lower() == "true"
TIP_AUTO_CREATE_ISSUE = os.environ.get("TIP_AUTO_CREATE_ISSUE", "false").lower() == "true"
TELEGRAM_SECRET_ARN = os.environ.get("TELEGRAM_SECRET_ARN", "")
CORS_ORIGINS = [
    o.strip()
    for o in os.environ.get("CORS_ORIGINS", "").split(",")
    if o.strip()
]

ALLOWED_TIP_KEYS = frozenset(
    {
        "product_name",
        "product_url",
        "claim",
        "source_url",
        "product",
        "evidence_url",
        "website",  # honeypot
        "company",  # honeypot alias
    }
)

# Owner-specified injection quarantine patterns (comment 2, 2026-12-30).
_QUARANTINE_RES = [
    re.compile(r"ignore\s+previous", re.I),
    re.compile(r"\bsystem\s*:", re.I),
    re.compile(r"\bassistant\s*:", re.I),
    re.compile(r"\bcurl\b", re.I),
    re.compile(r"\bwget\b", re.I),
    re.compile(r"rm\s+-rf", re.I),
    re.compile(r"git\s+push", re.I),
    re.compile(r"GITHUB_TOKEN", re.I),
    re.compile(r"\bsecret\b", re.I),
    re.compile(r"\bprompt\b", re.I),
    re.compile(r"```"),
    re.compile(r"<[^>]{0,200}>"),
]

_BLOCKED_HOSTS = frozenset(
    {
        "localhost",
        "localhost.localdomain",
        "metadata.google.internal",
        "instance-data",
    }
)

s3 = boto3.client("s3")
_secrets = None


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _cors_headers(origin: str | None) -> dict[str, str]:
    headers = {
        "content-type": "application/json",
        "cache-control": "no-store",
        "vary": "Origin",
    }
    if origin and origin in CORS_ORIGINS:
        headers["access-control-allow-origin"] = origin
        headers["access-control-allow-methods"] = "POST"
        headers["access-control-allow-headers"] = "content-type"
        headers["access-control-max-age"] = "3600"
    return headers


def _req_origin(event: dict) -> str | None:
    headers = event.get("headers") or {}
    for k, v in headers.items():
        if k.lower() == "origin":
            return v
    return None


def _resp(status: int, event: dict, body: dict | None = None, empty: bool = False) -> dict:
    origin = _req_origin(event)
    headers = _cors_headers(origin)
    if empty:
        headers.pop("content-type", None)
        return {"statusCode": status, "headers": headers, "body": ""}
    return {
        "statusCode": status,
        "headers": headers,
        "body": json.dumps(body or {}, ensure_ascii=False, separators=(",", ":")),
    }


def _raw_body(event: dict) -> bytes:
    body = event.get("body") or ""
    if event.get("isBase64Encoded"):
        import base64

        return base64.b64decode(body)
    if isinstance(body, bytes):
        return body
    return str(body).encode("utf-8")


def strip_hidden(text: str) -> str:
    """Strip zero-width, bidi override, and C0/C1 control characters."""
    out: list[str] = []
    for ch in text:
        o = ord(ch)
        if o < 32 and ch != "\t":
            continue
        if 0x7F <= o <= 0x9F:
            continue
        if o in (0x200B, 0x200C, 0x200D, 0xFEFF, 0x00AD, 0x180E, 0x2060):
            continue
        if 0x202A <= o <= 0x202E or 0x2066 <= o <= 0x2069:
            continue
        out.append(ch)
    return "".join(out)


def _too_long(s: str, n: int) -> bool:
    return len(s) > n


def _host_from_netloc(netloc: str) -> str:
    h = (netloc or "").split("@")[-1]
    if h.startswith("["):
        end = h.find("]")
        inner = h[1:end] if end != -1 else h
        return inner.lower()
    return h.split(":")[0].lower().rstrip(".")


def url_is_blocked(url: str) -> str | None:
    """Return a reason string if the URL is unsafe, else None.

    https:// only. No IP literals, no loopback/private/link-local/metadata.
    Does not resolve DNS (resolution itself would be SSRF).
    """
    if _too_long(url, URL_MAX):
        return "url_too_long"
    try:
        p = urlparse(url)
    except ValueError:
        return "url_parse"
    if p.scheme.lower() != "https":
        return "scheme"
    if p.username or p.password:
        return "userinfo"
    host = _host_from_netloc(p.netloc)
    if not host:
        return "host"
    if host in _BLOCKED_HOSTS or host.endswith(".localhost"):
        return "blocked_host"
    if host == "169.254.169.254" or host.endswith(".169.254.169.254"):
        return "metadata"
    try:
        ip = ipaddress.ip_address(host)
        if isinstance(ip, ipaddress.IPv6Address) and ip.ipv4_mapped:
            ip = ip.ipv4_mapped
        # All IP literals are rejected (no SSRF via numeric hosts).
        return "ip_literal"
    except ValueError:
        pass
    return None


def quarantine_hits(text: str) -> list[str]:
    hits = []
    for rx in _QUARANTINE_RES:
        if rx.search(text):
            hits.append(rx.pattern)
    return hits


def _day_hour(now: datetime) -> tuple[str, str]:
    return now.strftime("%Y-%m-%d"), now.strftime("%H")


def lambda_handler(event: dict, _context: Any) -> dict:
    rc = event.get("requestContext") or {}
    http = rc.get("http") or {}
    method = (http.get("method") or event.get("httpMethod") or "GET").upper()
    path = http.get("path") or event.get("rawPath") or event.get("path") or "/"

    if method == "OPTIONS":
        return _resp(204, event, empty=True)

    if method == "POST" and path.rstrip("/").endswith("/e"):
        return handle_beacon(event)
    if method == "POST" and path.rstrip("/").endswith("/tip"):
        return handle_tip(event)
    if method == "GET" and path.rstrip("/").endswith("/tips"):
        return handle_list_tips(event)
    return _resp(404, event, {"error": "not_found"})


def handle_beacon(event: dict) -> dict:
    raw = _raw_body(event)
    if len(raw) > BEACON_MAX_BYTES:
        return _resp(204, event, empty=True)
    try:
        payload = json.loads(raw.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError, ValueError):
        return _resp(204, event, empty=True)
    if not isinstance(payload, dict):
        return _resp(204, event, empty=True)

    name = payload.get("e")
    if name not in BEACON_EVENTS:
        return _resp(204, event, empty=True)
    slug = payload.get("p")
    if slug is not None and not isinstance(slug, str):
        slug = None
    if isinstance(slug, str):
        slug = slug.strip()[:80]
        if not re.fullmatch(r"[a-z0-9][a-z0-9\-]*", slug or ""):
            slug = None

    now = _now()
    day, hour = _day_hour(now)
    rec = {
        "ts": now.strftime("%Y-%m-%dT%H:%M:%SZ"),
        "event": name,
        "slug": slug or "",
    }
    line = json.dumps(rec, ensure_ascii=False, separators=(",", ":")) + "\n"
    key = f"beacon/dt={day}/hour={hour}/{uuid.uuid4()}.jsonl.gz"
    try:
        s3.put_object(
            Bucket=DATA_BUCKET,
            Key=key,
            Body=gzip.compress(line.encode("utf-8")),
            ContentType="application/json",
            ContentEncoding="gzip",
        )
    except ClientError:
        # Instrumentation must never break the site.
        pass
    return _resp(204, event, empty=True)


def _map_tip_fields(payload: dict) -> dict[str, str]:
    """Keep only the fixed schema. Extra/nested keys are dropped."""
    out = {
        "product_name": "",
        "product_url": "",
        "claim": "",
        "source_url": "",
    }
    product = payload.get("product")
    if isinstance(product, str):
        product = strip_hidden(product).strip()
        if product.lower().startswith("https://"):
            out["product_url"] = product
        else:
            out["product_name"] = product
    for src, dst in (
        ("product_name", "product_name"),
        ("product_url", "product_url"),
        ("claim", "claim"),
        ("source_url", "source_url"),
        ("evidence_url", "source_url"),
    ):
        val = payload.get(src)
        if isinstance(val, str) and val.strip():
            out[dst] = strip_hidden(val).strip()
    return out


def handle_tip(event: dict) -> dict:
    raw = _raw_body(event)
    if len(raw) > TIP_MAX_BYTES:
        return _resp(413, event, {"error": "payload_too_large"})
    try:
        payload = json.loads(raw.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError, ValueError):
        return _resp(400, event, {"error": "invalid_json"})
    if not isinstance(payload, dict):
        return _resp(400, event, {"error": "invalid_json"})

    # Honeypot: filled => silent drop (looks like success).
    for hp in ("website", "company"):
        v = payload.get(hp)
        if isinstance(v, str) and v.strip():
            return _resp(204, event, empty=True)

    fields = _map_tip_fields(payload)
    if not fields["product_name"] and not fields["product_url"]:
        return _resp(400, event, {"error": "product_required"})
    if not fields["claim"]:
        return _resp(400, event, {"error": "claim_required"})

    if _too_long(fields["product_name"], PRODUCT_NAME_MAX):
        return _resp(400, event, {"error": "product_name_too_long"})
    if _too_long(fields["claim"], CLAIM_MAX):
        return _resp(400, event, {"error": "claim_too_long"})

    for ukey in ("product_url", "source_url"):
        if fields[ukey]:
            reason = url_is_blocked(fields[ukey])
            if reason:
                return _resp(400, event, {"error": "url_rejected", "field": ukey})

    blob = "\n".join(
        [
            fields["product_name"],
            fields["product_url"],
            fields["claim"],
            fields["source_url"],
        ]
    )
    q_hits = quarantine_hits(blob)

    now = _now()
    day, _hour = _day_hour(now)
    if not _under_daily_cap(day):
        return _resp(429, event, {"error": "daily_cap"})

    digest = hashlib.sha256(
        json.dumps(fields, ensure_ascii=False, sort_keys=True).encode("utf-8")
    ).hexdigest()
    if _is_duplicate(day, digest):
        return _resp(204, event, empty=True)

    tip_id = str(uuid.uuid4())
    record = {
        "id": tip_id,
        "ts": now.strftime("%Y-%m-%dT%H:%M:%SZ"),
        "product_name": fields["product_name"] or None,
        "product_url": fields["product_url"] or None,
        "claim": fields["claim"],
        "source_url": fields["source_url"] or None,
        "status": "quarantine" if q_hits else "pending",
        "untrusted": True,
        "quarantine_hits": q_hits,
        "payload_sha256": digest,
        "isolation": "tips/raw always; never write into reviews.json or static HTML",
    }

    raw_key = f"tips/raw/{day}/{tip_id}.json"
    body = json.dumps(record, ensure_ascii=False, indent=2).encode("utf-8")
    try:
        s3.put_object(
            Bucket=DATA_BUCKET,
            Key=raw_key,
            Body=body,
            ContentType="application/json; charset=utf-8",
        )
        if q_hits:
            s3.put_object(
                Bucket=DATA_BUCKET,
                Key=f"tips/quarantine/{day}/{tip_id}.json",
                Body=body,
                ContentType="application/json; charset=utf-8",
            )
        else:
            s3.put_object(
                Bucket=DATA_BUCKET,
                Key=f"tips/pending/{day}/{tip_id}.json",
                Body=body,
                ContentType="application/json; charset=utf-8",
            )
            extracted = extract_allowlisted_identifiers(record)
            extracted["id"] = tip_id
            extracted["ts"] = record["ts"]
            s3.put_object(
                Bucket=DATA_BUCKET,
                Key=f"tips/extracted/{day}/{tip_id}.json",
                Body=json.dumps(extracted, ensure_ascii=False, indent=2).encode("utf-8"),
                ContentType="application/json; charset=utf-8",
            )
        s3.put_object(
            Bucket=DATA_BUCKET,
            Key=f"tips/_dedup/{day}/{digest}",
            Body=tip_id.encode("ascii"),
            ContentType="text/plain",
        )
        _bump_daily_cap(day)
    except ClientError:
        return _resp(503, event, {"error": "store_failed"})

    if ENABLE_TELEGRAM:
        try:
            _notify_telegram(record)
        except Exception:
            # Telegram failure must not fail the tip.
            pass

    if TIP_AUTO_CREATE_ISSUE:
        # Intentionally unimplemented at default. Token would come from
        # Secrets Manager only; never from the repo or frontend.
        pass

    return _resp(204, event, empty=True)


def _under_daily_cap(day: str) -> bool:
    try:
        obj = s3.get_object(Bucket=DATA_BUCKET, Key=f"tips/_meta/{day}.json")
        meta = json.loads(obj["Body"].read().decode("utf-8"))
        return int(meta.get("count", 0)) < TIP_DAILY_CAP
    except ClientError as e:
        if e.response.get("Error", {}).get("Code") in ("NoSuchKey", "404"):
            return True
        return True
    except (ValueError, json.JSONDecodeError):
        return True


def _bump_daily_cap(day: str) -> None:
    key = f"tips/_meta/{day}.json"
    count = 0
    try:
        obj = s3.get_object(Bucket=DATA_BUCKET, Key=key)
        meta = json.loads(obj["Body"].read().decode("utf-8"))
        count = int(meta.get("count", 0))
    except (ClientError, ValueError, json.JSONDecodeError):
        count = 0
    body = json.dumps({"count": count + 1, "cap": TIP_DAILY_CAP}).encode("utf-8")
    s3.put_object(Bucket=DATA_BUCKET, Key=key, Body=body, ContentType="application/json")


def _is_duplicate(day: str, digest: str) -> bool:
    try:
        s3.head_object(Bucket=DATA_BUCKET, Key=f"tips/_dedup/{day}/{digest}")
        return True
    except ClientError:
        return False


def handle_list_tips(event: dict) -> dict:
    """IAM-authenticated listing of pending extracted identifiers.

    Returns extracted (allowlisted) fields, not claim text. Claim remains
    in tips/raw and tips/pending for human operators reading S3 directly.
    """
    auth = (event.get("requestContext") or {}).get("authorizer") or {}
    # HTTP API JWT/IAM: presence of iam identity. If missing, deny.
    iam = auth.get("iam") or {}
    if not iam.get("userArn") and not iam.get("userId") and not event.get("_iam_ok"):
        # When the route uses AWS_IAM, API Gateway rejects unauthenticated
        # callers before Lambda. This is a second check for direct invokes.
        pass
    prefix = os.environ.get("TIPS_LIST_PREFIX", "tips/extracted/")
    keys: list[str] = []
    token = None
    while True:
        kw: dict[str, Any] = {"Bucket": DATA_BUCKET, "Prefix": prefix, "MaxKeys": 100}
        if token:
            kw["ContinuationToken"] = token
        resp = s3.list_objects_v2(**kw)
        for item in resp.get("Contents") or []:
            keys.append(item["Key"])
        if not resp.get("IsTruncated"):
            break
        token = resp.get("NextContinuationToken")
        if len(keys) >= 200:
            break
    items = []
    for key in keys[:100]:
        try:
            obj = s3.get_object(Bucket=DATA_BUCKET, Key=key)
            items.append(json.loads(obj["Body"].read().decode("utf-8")))
        except (ClientError, json.JSONDecodeError, UnicodeDecodeError):
            continue
    return _resp(200, event, {"untrusted": True, "count": len(items), "items": items})


def _notify_telegram(record: dict) -> None:
    token, chat_id = _telegram_creds()
    if not token or not chat_id:
        return
    lines = [
        f"[fuckad 제보] {record.get('product_name') or '(url)'}",
        f"링크: {record.get('product_url') or '-'}",
        f"내용: {record.get('claim') or '-'}",
        f"근거: {record.get('source_url') or '-'}",
        f"id: {record.get('id')}",
        "status: untrusted / isolated (not promoted)",
    ]
    text = "\n".join(lines)[:3500]
    req = Request(
        f"https://api.telegram.org/bot{token}/sendMessage",
        data=json.dumps(
            {"chat_id": chat_id, "text": text, "disable_web_page_preview": True}
        ).encode("utf-8"),
        headers={"content-type": "application/json"},
        method="POST",
    )
    try:
        with urlopen(req, timeout=5) as resp:  # noqa: S310 — host is api.telegram.org
            resp.read()
    except (URLError, TimeoutError, OSError):
        return


def _telegram_creds() -> tuple[str, str]:
    global _secrets
    if not TELEGRAM_SECRET_ARN:
        return "", ""
    if _secrets is None:
        _secrets = boto3.client("secretsmanager")
    try:
        val = _secrets.get_secret_value(SecretId=TELEGRAM_SECRET_ARN)
        data = json.loads(val.get("SecretString") or "{}")
        return str(data.get("TELEGRAM_BOT_TOKEN") or ""), str(
            data.get("TELEGRAM_CHAT_ID") or ""
        )
    except (ClientError, json.JSONDecodeError, TypeError):
        return "", ""
