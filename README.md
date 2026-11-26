# Shadow Route

Monitor the BGP origin of 10.150.0.0/24 from AS152 in a five-AS SEED lab.

## Before starting

Use an x86-64 Ubuntu 20.04 SEED VM with Docker, Docker Compose, internet access and a current Firefox browser. Run commands inside the VM as your normal seed user. Open a terminal with Ctrl+Alt+T. Run one command at a time and continue after it succeeds.

## Terminal 1 — Download and set up

On GitHub, click Code and copy the HTTPS clone URL. Run the following commands. When prompted, paste that URL.

```bash
mkdir -p ~/labs
cd ~/labs
read -rp "GitHub HTTPS URL: " repo
git clone "$repo" ShadowRoute
cd ShadowRoute
```

For a ZIP download, extract it under ~/labs and name the folder containing setup.sh ShadowRoute. Then run:

```bash
cd ~/labs/ShadowRoute
sudo apt update
sudo apt install -y git python3-pip
docker ps
bash setup.sh
bash start-lab.sh
```

An empty docker ps table is fine. If Docker is stopped, run `sudo systemctl start docker`. If docker ps reports permission denied on your personal lab VM, run `sudo usermod -aG docker "$USER"`, log out of Ubuntu and log back in. Docker group membership gives administrative access to the VM.

## Terminal 1 — Verify and monitor

```bash
sudo python3 detector/detector.py --once
sudo python3 detector/detector.py
```

Expected baseline: NORMAL, origin 150, path [3, 2, 150]. If the route is missing immediately after startup, wait 30 seconds and check again. Leave the continuous detector running. It prints changes to the route or status.

## Terminal 2 — Dashboard

Open a second terminal and run:

```bash
cd ~/labs/ShadowRoute
pip install streamlit_autorefresh
pip install streamlit
sudo python3 -m streamlit run dashboard/app.py --server.address 127.0.0.1
```

Press Enter if asked for an optional email. Open http://127.0.0.1:8501 in Firefox inside the VM. Click Create account, sign in and compare the dashboard with Terminal 1. Leave this terminal running.

## Terminal 3 — Independent check

```bash
cd ~/labs/ShadowRoute
docker exec as152brd-router0-10.152.0.254 birdc show route 10.150.0.0/24 all
sudo python3 tests/test_detector.py
```

Look for BGP.as_path 3 2 150 and six passing parser tests. If Firefox shows a blank page, run `curl -sS http://127.0.0.1:8501/_stcore/health`. If it returns ok and you have Firefox 83, run `sudo apt update && sudo apt install --only-upgrade firefox`, close all Firefox windows and reopen the page.

## Stop and restart

Press Ctrl+C in the detector and Streamlit terminals. From ~/labs/ShadowRoute/shadow-output run `docker compose stop` or `docker-compose stop`. Next time run `bash start-lab.sh` from ~/labs/ShadowRoute and repeat the detector and dashboard commands.
