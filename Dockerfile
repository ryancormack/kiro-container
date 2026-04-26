FROM public.ecr.aws/amazonlinux/amazonlinux:2023

RUN dnf install -y unzip git && \
    dnf clean all && \
    rm -rf /var/cache/dnf

# Install Kiro CLI (aarch64 — Apple Containers runs on Apple silicon only)
RUN curl --proto '=https' --tlsv1.2 -sSf \
      'https://desktop-release.q.us-east-1.amazonaws.com/latest/kirocli-aarch64-linux.zip' \
      -o /tmp/kirocli.zip && \
    unzip /tmp/kirocli.zip -d /tmp/kirocli && \
    Q_INSTALL_GLOBAL=1 Q_SKIP_SETUP=1 /tmp/kirocli/kirocli/install.sh && \
    rm -rf /tmp/kirocli.zip /tmp/kirocli

RUN mkdir -p /root/.kiro /workspace

WORKDIR /workspace

ENTRYPOINT ["kiro-cli"]
