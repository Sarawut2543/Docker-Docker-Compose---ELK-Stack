FROM docker.elastic.co/beats/filebeat:8.15.0
USER root
COPY filebeat.yml /usr/share/filebeat/filebeat.yml
RUN chown root:root /usr/share/filebeat/filebeat.yml && chmod 644 /usr/share/filebeat/filebeat.yml
USER filebeat

# Ensure default command is preserved
CMD ["filebeat","-e","-c","/usr/share/filebeat/filebeat.yml"]
