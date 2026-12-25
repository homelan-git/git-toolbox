FROM registry.fedoraproject.org/fedora-toolbox:45@sha256:04e42272db0691f164f42548b6efccb3e740962aa83d2e47c9e98bc88515538c

# Version with "v", exactly like the release tag: Renovate looks it up for the checksum.
# Nothing may be between the next three lines.
# renovate: datasource=github-release-attachments depName=git-ecosystem/git-credential-manager versioning=semver
ARG GCM_VERSION=v3.0.2
ARG GCM_SHA256=b8e59e22a830006ca4d93e34513effbb2d9fc0c45d9ccf40395eaab7c4c1b97e
ARG GCM_ARCH=x64

LABEL org.opencontainers.image.title="git-toolbox"
LABEL org.opencontainers.image.description="Git development toolbox for Fedora CoreOS"
LABEL org.opencontainers.image.source="https://github.com/homelan-git/git-toolbox"
LABEL org.opencontainers.image.documentation="https://github.com/homelan-git/git-toolbox#readme"
LABEL org.opencontainers.image.vendor="homelan-git"
# version, revision and created are set by the workflow

RUN dnf5 install -y \
    git \
    git-filter-repo git-lfs git-revise git-delta \
    gnupg2 \
    pass \
    pgp-tools \
    libicu \
    pinentry \
    openssh-clients \
    curl \
    && dnf5 clean all

RUN curl \
    --fail \
    --show-error \
    --location \
    --retry 10 \
    --retry-all-errors \
    --retry-delay 3 \
    --connect-timeout 30 \
    --max-time 300 \
    "https://github.com/git-ecosystem/git-credential-manager/releases/download/${GCM_VERSION}/gcm-linux-${GCM_ARCH}-${GCM_VERSION#v}.tar.gz" \
    -o /tmp/gcm.tar.gz \
    && echo "${GCM_SHA256}  /tmp/gcm.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/gcm.tar.gz -C /usr/local/bin \
    && rm /tmp/gcm.tar.gz

RUN git config --system core.pager delta \
    && git config --system interactive.diffFilter "delta --color-only" \
    && git config --system delta.navigate true \
    && git config --system delta.line-numbers true \
    && git config --system delta.side-by-side true

COPY bin/git-wrapper /usr/local/bin/git-wrapper
RUN chmod 0755 /usr/local/bin/git-wrapper

CMD ["/bin/bash"]
