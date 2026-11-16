#!/bin/bash
# Détecte le lidar branché : port, vitesse (baudrate) et type. Arrêter tout driver avant (port occupé).
python3 -c "import serial" 2>/dev/null || { echo "Installer : sudo apt install python3-serial"; exit 1; }
ls /dev/ttyUSB* /dev/ttyACM* >/dev/null 2>&1 || { echo "Aucun port série. Repasser l'USB à la VM, puis : lsusb ; dmesg | tail"; exit 1; }
echo "USB :"; lsusb | grep -iE "cp210|ch34|ftdi|silicon|serial" || echo "  (aucun adaptateur série reconnu)"
python3 - <<'PY'
import glob, time, serial

def rplidar(s):
    s.reset_input_buffer(); s.write(b'\xA5\x50'); time.sleep(.3)
    d = s.read(27)
    if len(d) >= 27 and d[:2] == b'\xA5\x5A':
        return "RPLidar (modèle 0x%02X, firmware %d.%02d)" % (d[7], d[9], d[8]), "ros2 launch rplidar_ros rplidar_<modele>_launch.py"

def stream(s, head, size):
    s.reset_input_buffer(); time.sleep(.6)
    d = s.read(size * 4)
    return any(d[i:i+len(head)] == head and d[i+size] == head[0] for i in range(len(d) - size))

def lds01(s):
    s.reset_input_buffer(); s.write(b'b'); time.sleep(.5)
    d = s.read(400); s.write(b'e')
    if any(d[i] == 0xFA and 0xA0 <= d[i+1] <= 0xDB and d[i+42] == 0xFA for i in range(len(d) - 43)):
        return "LDS-01 (HLS-LFCD2)", "ros2 launch hls_lfcd_lds_driver hlds_laser.launch.py frame_id:=laser"

def ld(s):
    if stream(s, b'\x54\x2c', 47):
        return "LDS-02 (LD08) ou LD19", "ros2 launch ld08_driver ld08.launch.py"

found = []
for port in sorted(glob.glob('/dev/ttyUSB*') + glob.glob('/dev/ttyACM*')):
    for baud in (115200, 230400, 256000, 460800, 1000000):
        print("  essai %s @ %d..." % (port, baud), flush=True)
        try:
            s = serial.Serial(port, baud, timeout=1)
        except Exception as e:
            print("  ouverture impossible :", e); break
        r = rplidar(s) or ld(s) or lds01(s)
        s.close()
        if r:
            found.append((port, baud) + r); break

print("\n=== RÉSULTAT ===")
if not found:
    print("Aucun lidar reconnu : alimentation, câble, ou modèle non géré (YDLidar...).")
for port, baud, name, cmd in found:
    print("%s : %s à %d bauds\n  -> %s" % (port, name, baud, cmd))
PY
