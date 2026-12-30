# GNS3 Multi-VLAN VoIP Lab (FreePBX + baresip + Linphone)

> **[English](#-english)** | **[Français](#-français)**

---

## 🇬🇧 English

A segmented **multi-VLAN VoIP telephony lab** built in **GNS3** using **FreePBX 16.0.33 (Asterisk 18.16.0)** as the central PJSIP registrar, headless **Ubuntu Docker** containers running **baresip v1.1.0**, a **Linux Mint** host running **Linphone**, and external **Wi-Fi smartphone integration** via host-based `iptables` SIP/RTP NAT forwarding.

### Author
* **Fouenang Miguel Bruce** — ENSP Douala (GRT5)

### Architecture & VLAN Plan
| VLAN | Zone Name | Purpose | Connected Devices |
| :--- | :--- | :--- | :--- |
| **VLAN 10** | `OFFICE` | Standard data / packet communications | PC1 (VPCS), PC2 (VPCS) |
| **VLAN 20** | `SERVER` | Central VoIP telephony server | AsteriskNOW / FreePBX (`192.168.20.2`) |
| **VLAN 30** | `VOICE` | SIP client endpoints simulating IP phones | UbuntuDockerGuest-1 (`1001`), UbuntuDockerGuest-2 (`1002`), PhoneCloud / Linux Mint (`1003`) |

### Addressing & Extension Plan
| Extension | Display Name | Node / Device | Softphone | IP / Interface | Transport / Codecs |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `1001` | Alpine1 | `UbuntuDockerGuest-1` | baresip v1.1.0 | `192.168.30.14` (`eth0`) | UDP / `ulaw`, `alaw` (`h264`, `vp8`) |
| `1002` | Alpine2 | `UbuntuDockerGuest-2` | baresip v1.1.0 | `192.168.30.15` (`eth0`) | UDP / `ulaw`, `alaw` (`h264`, `vp8`) |
| `1003` | MintPc | Linux Mint (`PhoneCloud`) | Linphone | `192.168.30.13:5060` (`tap0`) | UDP / `ulaw`, `alaw`, `h264`, `vp8` |
| `1004` | phone-video | External Smartphone (Wi-Fi) | Linphone Mobile | `192.168.1.145` (via `wlo1` NAT) | UDP / `ulaw`, `alaw`, `h264`, `vp8` |
| **PBX** | FreePBX | AsteriskNOW / FreePBX | Asterisk 18.16.0 | `192.168.20.2` (VLAN 20) | PJSIP Registrar |

### Repository Structure
```text
gns3-voip-freepbx-lab/
├── README.md                              # Bilingual documentation (EN / FR)
├── .gitignore
├── docs/
│   ├── GNS3_VoIP_Lab_Report-v11.docx      # Full Lab Report (English)
│   ├── GNS3_VoIP_Lab_Report-v11-FR.docx   # Full Lab Report (French)
│   └── images/                            # Topology & verification screenshots
├── configs/
│   ├── ubuntu-guest-1/                    # Extension 1001 (192.168.30.14)
│   │   ├── interfaces
│   │   ├── baresip-config
│   │   └── accounts.example
│   └── ubuntu-guest-2/                    # Extension 1002 (192.168.30.15)
│       ├── interfaces
│       ├── baresip-config
│       └── accounts.example
└── scripts/
    ├── restore-tap0.sh                    # Brings tap0 UP + route to 192.168.20.0/24
    └── setup-sip-rtp-nat.sh               # iptables DNAT/MASQUERADE for 5060 & 10000:20000
```

### Quick Start & Recovery
1. **Restore `tap0` and the route to FreePBX (after host reboot):**
   ```bash
   ./scripts/restore-tap0.sh
   ```
2. **Enable SIP (`5060/udp`) and RTP (`10000:20000/udp`) forwarding for mobile Wi-Fi clients (`wlo1` → `tap0`):**
   ```bash
   ./scripts/setup-sip-rtp-nat.sh
   ```
   Point the mobile Linphone client to the Linux Mint host Wi-Fi IP (`192.168.1.123`) using **UDP**.
3. **Launch `baresip` inside the Ubuntu Docker containers:**
   ```bash
   baresip -f /root/.baresip -n eth0
   ```
   *Inside `baresip`:* `d1002` (dial), `a` (answer), `b` (hang up), `h` (help), `q` (quit).

### Key Technical Fixes Documented
* **Two-NIC conflict in Docker:** Pinned `sip_listen` and `net_interface` to `eth0` so `baresip` never binds to `eth1` (NAT).
* **Container persistence:** Committed the configured container (`docker commit <CONTAINER_ID> ubuntu-baresip:latest`) so `baresip` survives PC restarts.
* **FreePBX NAT & RTP settings:** Verified RTP Port Ranges `10000–20000`, `RTP Checksums = Yes`, `Strict RTP = Yes`, `RTP Symmetric = Yes`, `Rewrite Contact = Yes`, and `Force rport = Yes`.
* **Post-sleep recovery:** Diagnosed stalled GNS3 virtual NIC/bridge links when `tap0` and static routes remain intact but `ping 192.168.20.2` returns 100% loss.

### Security Note
All real SIP passwords and router credentials have been replaced with placeholders (`<PASSWORD>`). Copy `accounts.example` to `accounts` locally before running (ignored by `.gitignore`).

---

## 🇫🇷 Français

Un **laboratoire VoIP multi-VLAN segmenté** déployé sous **GNS3** avec **FreePBX 16.0.33 (Asterisk 18.16.0)** comme serveur d'enregistrement PJSIP central, des conteneurs **Ubuntu Docker** headless exécutant **baresip v1.1.0**, un hôte **Linux Mint** exécutant **Linphone**, et l'intégration d'un **smartphone Wi-Fi externe** via redirection NAT `iptables` SIP/RTP.

### Auteur
* **Fouenang Miguel Bruce** — ENSP Douala (GRT5)

### Architecture et plan VLAN
| VLAN | Nom de la zone | Rôle | Appareils connectés |
| :--- | :--- | :--- | :--- |
| **VLAN 10** | `OFFICE` | Communications de données standard | PC1 (VPCS), PC2 (VPCS) |
| **VLAN 20** | `SERVER` | Serveur de téléphonie VoIP central | AsteriskNOW / FreePBX (`192.168.20.2`) |
| **VLAN 30** | `VOICE` | Terminaux clients SIP simulant des téléphones IP | UbuntuDockerGuest-1 (`1001`), UbuntuDockerGuest-2 (`1002`), PhoneCloud / Linux Mint (`1003`) |

### Plan d'adressage et des extensions
| Extension | Nom affiché | Nœud / Appareil | Client softphone | IP / Interface | Transport / Codecs |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `1001` | Alpine1 | `UbuntuDockerGuest-1` | baresip v1.1.0 | `192.168.30.14` (`eth0`) | UDP / `ulaw`, `alaw` (`h264`, `vp8`) |
| `1002` | Alpine2 | `UbuntuDockerGuest-2` | baresip v1.1.0 | `192.168.30.15` (`eth0`) | UDP / `ulaw`, `alaw` (`h264`, `vp8`) |
| `1003` | MintPc | Linux Mint (`PhoneCloud`) | Linphone | `192.168.30.13:5060` (`tap0`) | UDP / `ulaw`, `alaw`, `h264`, `vp8` |
| `1004` | phone-video | Smartphone externe (Wi-Fi) | Linphone Mobile | `192.168.1.145` (via NAT `wlo1`) | UDP / `ulaw`, `alaw`, `h264`, `vp8` |
| **PBX** | FreePBX | AsteriskNOW / FreePBX | Asterisk 18.16.0 | `192.168.20.2` (VLAN 20) | Serveur d'enregistrement PJSIP |

### Structure du dépôt
```text
gns3-voip-freepbx-lab/
├── README.md                              # Documentation bilingue (EN / FR)
├── .gitignore
├── docs/
│   ├── GNS3_VoIP_Lab_Report-v11.docx      # Rapport complet (Anglais)
│   ├── GNS3_VoIP_Lab_Report-v11-FR.docx   # Rapport complet (Français)
│   └── images/                            # Topologie et captures de vérification
├── configs/
│   ├── ubuntu-guest-1/                    # Extension 1001 (192.168.30.14)
│   │   ├── interfaces
│   │   ├── baresip-config
│   │   └── accounts.example
│   └── ubuntu-guest-2/                    # Extension 1002 (192.168.30.15)
│       ├── interfaces
│       ├── baresip-config
│       └── accounts.example
└── scripts/
    ├── restore-tap0.sh                    # Réactive tap0 + route vers 192.168.20.0/24
    └── setup-sip-rtp-nat.sh               # iptables DNAT/MASQUERADE pour 5060 & 10000:20000
```

### Démarrage rapide et reprise
1. **Réactiver `tap0` et la route vers FreePBX (après redémarrage) :**
   ```bash
   ./scripts/restore-tap0.sh
   ```
2. **Activer la redirection SIP (`5060/udp`) et RTP (`10000:20000/udp`) pour les clients mobiles Wi-Fi (`wlo1` → `tap0`) :**
   ```bash
   ./scripts/setup-sip-rtp-nat.sh
   ```
   Configurer l'application mobile Linphone vers l'IP Wi-Fi de l'hôte Linux Mint (`192.168.1.123`) en **UDP**.
3. **Lancer `baresip` dans les conteneurs Docker Ubuntu :**
   ```bash
   baresip -f /root/.baresip -n eth0
   ```
   *Dans `baresip` :* `d1002` (composer), `a` (répondre), `b` (raccrocher), `h` (aide), `q` (quitter).

### Principaux correctifs documentés
* **Conflit double carte réseau sous Docker :** Fixation de `sip_listen` et `net_interface` sur `eth0` afin d'éviter que `baresip` n'utilise `eth1` (NAT).
* **Persistance des conteneurs :** Sauvegarde de l'image locale (`docker commit <CONTAINER_ID> ubuntu-baresip:latest`) pour conserver `baresip` après extinction du PC.
* **Paramètres NAT & RTP FreePBX :** Plage RTP `10000–20000`, `RTP Checksums = Yes`, `Strict RTP = Yes`, `RTP Symmetric = Yes`, `Rewrite Contact = Yes` et `Force rport = Yes`.
* **Reprise après mise en veille :** Diagnostic des liens virtuels GNS3 bloqués lorsque `tap0` et les routes statiques sont présents mais que `ping 192.168.20.2` renvoie 100 % de perte.

### Note de sécurité
Tous les mots de passe SIP et identifiants routeur réels ont été remplacés par des espaces réservés (`<PASSWORD>`). Copiez `accounts.example` vers `accounts` en local avant exécution (exclu par `.gitignore`).