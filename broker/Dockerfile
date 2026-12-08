# syntax=docker/dockerfile:1
#
# LavinMQ, the MQTT broker every Doom packet goes through. The version DooMQ
# is tested with, see its docker-compose.yml.
FROM cloudamqp/lavinmq:2.11.1
COPY lavinmq.ini /etc/lavinmq/lavinmq.ini
COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh
# 15672 is the management API and MQTT over WebSocket on /mqtt: the only
# port that needs a public domain
EXPOSE 15672
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
