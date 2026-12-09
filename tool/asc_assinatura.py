"""Signing for the TestFlight workflow (.github/workflows/testflight.yml).

    python3 tool/asc_assinatura.py criar <pasta>
    python3 tool/asc_assinatura.py revogar <pasta>

`criar` makes a fresh key and, through the App Store Connect API, an Apple
Distribution certificate and an App Store profile named "CapiTermas CI" for
com.capitermas.app (the Release build of ios/Runner is set to sign with
them). If the App ID (bundle id) is not registered yet, it registers it
first, and turns on the App ID capabilities the app needs (CAPACIDADES). It writes key.pem, cert.der, perfil.mobileprovision and ids.txt to
<pasta>. `revogar` revokes that certificate and deletes the profile once the
build is uploaded: no private key outlives the run, and builds already sent
are not affected (Apple re-signs them).

Needs ASC_KEY_ID, ASC_ISSUER_ID and ASC_KEY_PATH (the .p8 file), and the
PyJWT and cryptography packages.
"""
import base64
import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

import jwt

API = "https://api.appstoreconnect.apple.com/v1"
BUNDLE = "com.capitermas.app"
NOME_DO_BUNDLE = "CapiTermas"
PERFIL = "CapiTermas CI"


def _token():
    with open(os.environ["ASC_KEY_PATH"]) as f:
        chave = f.read()
    agora = int(time.time())
    return jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"], "iat": agora, "exp": agora + 900, "aud": "appstoreconnect-v1"},
        chave,
        algorithm="ES256",
        headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"},
    )


def _api(metodo, caminho, corpo=None):
    req = urllib.request.Request(
        API + caminho,
        method=metodo,
        data=json.dumps(corpo).encode() if corpo is not None else None,
        headers={"Authorization": "Bearer " + _token(), "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req) as r:
            texto = r.read()
    except urllib.error.HTTPError as e:
        sys.exit(f"App Store Connect: {metodo} {caminho}: {e.code} {e.read().decode()}")
    return json.loads(texto) if texto else None


def _apagar_perfis():
    for p in _api("GET", f"/profiles?filter[name]={urllib.parse.quote(PERFIL)}&limit=200")["data"]:
        _api("DELETE", f"/profiles/{p['id']}")


# Capabilities beyond the defaults (what a Runner.entitlements would ask
# for): the profile only carries a capability the App ID has turned on.
# CapiTermas has no entitlements today. When in-app purchases arrive, the
# IN_APP_PURCHASE capability is on by default for every App ID.
CAPACIDADES = []


def _capacidades(bundle_id):
    tem = {
        c["attributes"]["capabilityType"]
        for c in _api("GET", f"/bundleIds/{bundle_id}/bundleIdCapabilities")["data"]
    }
    for tipo in CAPACIDADES:
        if tipo in tem:
            continue
        _api(
            "POST",
            "/bundleIdCapabilities",
            {
                "data": {
                    "type": "bundleIdCapabilities",
                    "attributes": {"capabilityType": tipo},
                    "relationships": {"bundleId": {"data": {"type": "bundleIds", "id": bundle_id}}},
                }
            },
        )
        print(f"capacidade {tipo} ligada no App ID")


def _bundle():
    """The App ID for BUNDLE, registered now if it does not exist yet."""
    bundles = _api("GET", f"/bundleIds?filter[identifier]={BUNDLE}&limit=200")["data"]
    for b in bundles:
        if b["attributes"]["identifier"] == BUNDLE:
            return b
    bundle = _api(
        "POST",
        "/bundleIds",
        {
            "data": {
                "type": "bundleIds",
                "attributes": {"identifier": BUNDLE, "name": NOME_DO_BUNDLE, "platform": "IOS"},
            }
        },
    )["data"]
    print(f"identificador {BUNDLE} registrado na conta da Apple")
    return bundle


def criar(pasta):
    os.makedirs(pasta, exist_ok=True)
    chave = os.path.join(pasta, "key.pem")
    csr = os.path.join(pasta, "pedido.csr")
    subprocess.run(["openssl", "genrsa", "-out", chave, "2048"], check=True, capture_output=True)
    subprocess.run(
        ["openssl", "req", "-new", "-key", chave, "-out", csr, "-subj", "/CN=CapiTermas CI/O=CHS/C=BR"],
        check=True,
        capture_output=True,
    )
    with open(csr) as f:
        pedido = f.read()
    cert = _api(
        "POST",
        "/certificates",
        {"data": {"type": "certificates", "attributes": {"certificateType": "DISTRIBUTION", "csrContent": pedido}}},
    )["data"]
    with open(os.path.join(pasta, "cert.der"), "wb") as f:
        f.write(base64.b64decode(cert["attributes"]["certificateContent"]))

    bundle = _bundle()
    _capacidades(bundle["id"])
    _apagar_perfis()
    perfil = _api(
        "POST",
        "/profiles",
        {
            "data": {
                "type": "profiles",
                "attributes": {"name": PERFIL, "profileType": "IOS_APP_STORE"},
                "relationships": {
                    "bundleId": {"data": {"type": "bundleIds", "id": bundle["id"]}},
                    "certificates": {"data": [{"type": "certificates", "id": cert["id"]}]},
                },
            }
        },
    )["data"]
    with open(os.path.join(pasta, "perfil.mobileprovision"), "wb") as f:
        f.write(base64.b64decode(perfil["attributes"]["profileContent"]))
    with open(os.path.join(pasta, "ids.txt"), "w") as f:
        f.write(cert["id"])
    os.remove(csr)
    print("certificado e perfil criados")


def revogar(pasta):
    ids = os.path.join(pasta, "ids.txt")
    if os.path.exists(ids):
        with open(ids) as f:
            _api("DELETE", f"/certificates/{f.read().strip()}")
        print("certificado revogado")
    _apagar_perfis()


def registrar(_pasta=None):
    """Registers the App ID and says whether the app exists in App Store Connect."""
    _bundle()
    print(f"identificador {BUNDLE} pronto")
    apps = _api("GET", f"/apps?filter[bundleId]={BUNDLE}")["data"]
    if apps:
        print(f"app no App Store Connect: {apps[0]['attributes']['name']} (id {apps[0]['id']})")
    else:
        print("::warning::o app ainda NAO existe no App Store Connect: crie-o antes do TestFlight")


if __name__ == "__main__":
    {"criar": criar, "revogar": revogar, "registrar": registrar}[sys.argv[1]](
        sys.argv[2] if len(sys.argv) > 2 else None
    )
