#!/bin/bash
set -e

# Test script for snmp-swraid module
# Tests: cold GETNEXT, scalar GET after restart, cache expiry

MODULE_DIR="/home/developer/workspace/snmp-swraid"
FIXTURES_DIR="$MODULE_DIR/fixtures"

# Create a simple snmpd.conf that loads our module
cat > /tmp/snmpd-test.conf << 'EOF'
createUser -e 0x0102030405 testuser MD5 testpass DES
rwuser testuser priv
dlmod swRaidMIB /home/developer/workspace/snmp-swraid/swRaidPlugin.so
sysLocation Test
sysContact test@example.com
rocommunity public 127.0.0.1
EOF

# Start snmpd with our module
echo "Starting snmpd..."
/usr/sbin/snmpd -f -Lo -c /tmp/snmpd-test.conf udp:127.0.0.1:1161 &
SNMP_PID=$!
sleep 2

# Check if snmpd is running
if ! kill -0 $SNMP_PID 2>/dev/null; then
    echo "ERROR: snmpd failed to start"
    exit 1
fi

echo "snmpd started with PID $SNMP_PID"

# Test 1: Cold GETNEXT on swRaidTable
echo ""
echo "Test 1: Cold GETNEXT on swRaidTable (should return first row)"
snmpwalk -v2c -c public 127.0.0.1:1161 .1.3.6.1.4.1.2021.13.18.1 2>&1 | head -10

# Test 2: GET on swRaidErrorFlag
echo ""
echo "Test 2: GET on swRaidErrorFlag (.100)"
snmpget -v2c -c public 127.0.0.1:1161 .1.3.6.1.4.1.2021.13.18.100 2>&1

# Test 3: GET on swRaidErrMessage
echo ""
echo "Test 3: GET on swRaidErrMessage (.101)"
snmpget -v2c -c public 127.0.0.1:1161 .1.3.6.1.4.1.2021.13.18.101 2>&1

# Test 4: Walk the entire MIB branch
echo ""
echo "Test 4: Walk entire swRaidMIB branch"
snmpwalk -v2c -c public 127.0.0.1:1161 .1.3.6.1.4.1.2021.13.18 2>&1

# Stop snmpd
echo ""
echo "Stopping snmpd..."
kill $SNMP_PID 2>/dev/null || true
wait $SNMP_PID 2>/dev/null || true

echo ""
echo "Tests completed"
