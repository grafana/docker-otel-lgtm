FROM curlimages/curl:8.24.0@sha256:7e4453d5b75226300a567e6b7b865d8c0da503d1550bbf5cd57849d69c8d9d4c

COPY generate-traffic.sh /usr/local/bin/

ENTRYPOINT ["/usr/local/bin/generate-traffic.sh"]
