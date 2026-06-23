# Validation harness for the copilot-agents hub.
# Installs the GitHub Copilot CLI on a clean Linux image and runs the repo's
# structural validation. With credentials it also runs a live agent smoke test.
#
# Build (from repo root):
#   docker build -f dev/validate/Dockerfile -t copilot-agents-validate .
#
# Run offline structural checks (no auth needed):
#   docker run --rm copilot-agents-validate
#
# Run including the live Copilot smoke test (needs a Copilot-enabled token):
#   docker run --rm -e GH_TOKEN=$GH_TOKEN copilot-agents-validate

FROM node:22-bookworm-slim

# git + ca-certificates: Copilot CLI integrates with git and needs TLS roots.
RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install the official GitHub Copilot CLI globally.
RUN npm install -g @github/copilot

WORKDIR /repo

# Copy the whole repo so the harness validates exactly what ships.
COPY . /repo

# Copilot only operates inside trusted directories.
ENV COPILOT_TRUSTED_DIRECTORIES=/repo

RUN chmod +x dev/validate/validate.sh

ENTRYPOINT ["bash", "dev/validate/validate.sh"]
