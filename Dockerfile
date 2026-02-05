FROM kalilinux/kali-rolling

RUN apt update && \
    apt install -y metasploit-framework \
    python3 python3-pip \
    wget curl nano

# Install ngrok for backup connectivity
RUN wget https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.tgz && \
    tar -xvzf ngrok-v3-stable-linux-amd64.tgz -C /usr/local/bin && \
    chmod +x /usr/local/bin/ngrok

# Create startup script
COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 443 80 4444

CMD ["/start.sh"]
